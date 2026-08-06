<script setup lang="ts">
import { ref } from 'vue'

definePageMeta({ middleware: 'auth' })

const client = useSupabaseClient()
const toast = useToast()

const { data: messages, refresh } = await useAsyncData('admin-messages', async () => {
  const { data, error } = await client
    .from('guest_messages')
    .select('*')
    .order('created_at', { ascending: false })
  if (error) throw error
  return data || []
})

const deleteMessage = async (id: number) => {
  if (!confirm('Hapus pesan ini dari database?')) return
  const { error } = await client.from('guest_messages').delete().eq('id', id)
  if (!error) {
    await refresh()
    toast.add({ title: 'Terhapus', description: 'Pesan berhasil dihapus.', color: 'green' })
  } else {
    toast.add({ title: 'Error', description: error.message, color: 'red' })
  }
}
</script>

<template>
  <UContainer class="py-10 max-w-7xl mx-auto">
    <div class="mb-10 flex flex-col md:flex-row md:items-center justify-between gap-4">
      <div>
        <UButton to="/admin" variant="ghost" icon="i-heroicons-arrow-left" class="mb-3">Kembali ke Dashboard</UButton>
        <h1 class="text-4xl font-black tracking-tight flex items-center gap-3">
          <UIcon name="i-heroicons-chat-bubble-bottom-center-text" class="text-primary w-9 h-9" />
          Pesan & Masukan Pengunjung
        </h1>
        <p class="text-gray-500 dark:text-gray-400 mt-1">Daftar ide, saran, dan masukan yang dikirim oleh pengunjung website Anda.</p>
      </div>

      <UBadge color="primary" variant="soft" size="lg" class="self-start md:self-auto font-bold px-4 py-2">
        Total: {{ messages?.length || 0 }} Pesan
      </UBadge>
    </div>

    <!-- Messages List -->
    <div v-if="messages && messages.length > 0" class="grid grid-cols-1 md:grid-cols-2 gap-6">
      <UCard v-for="msg in messages" :key="msg.id" class="relative group">
        <template #header>
          <div class="flex items-center justify-between">
            <div class="flex items-center gap-3">
              <div class="w-10 h-10 rounded-full bg-primary/10 border border-primary/20 flex items-center justify-center text-primary font-bold">
                {{ msg.name.charAt(0).toUpperCase() }}
              </div>
              <div>
                <h3 class="font-bold text-gray-900 dark:text-white leading-snug">{{ msg.name }}</h3>
                <p class="text-xs text-gray-500">{{ msg.email || 'Tanpa Email' }}</p>
              </div>
            </div>

            <div class="flex items-center gap-1">
              <UIcon
                v-for="star in 5"
                :key="star"
                :name="star <= (msg.rating || 5) ? 'i-heroicons-star-20-solid' : 'i-heroicons-star'"
                :class="star <= (msg.rating || 5) ? 'text-yellow-400' : 'text-gray-400'"
                class="w-4 h-4"
              />
            </div>
          </div>
        </template>

        <p class="text-gray-700 dark:text-gray-300 text-sm whitespace-pre-wrap leading-relaxed">
          "{{ msg.message }}"
        </p>

        <template #footer>
          <div class="flex items-center justify-between text-xs text-gray-500">
            <span>
              {{ msg.created_at ? new Date(msg.created_at).toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit' }) : '-' }}
            </span>
            <UButton
              color="red"
              variant="ghost"
              icon="i-heroicons-trash"
              size="xs"
              @click="deleteMessage(msg.id)"
            >
              Hapus
            </UButton>
          </div>
        </template>
      </UCard>
    </div>

    <!-- Empty State -->
    <UCard v-else class="text-center py-20">
      <UIcon name="i-heroicons-inbox" class="w-16 h-16 text-gray-400 mx-auto mb-4" />
      <h3 class="text-lg font-bold text-gray-900 dark:text-white">Belum Ada Pesan Masuk</h3>
      <p class="text-gray-500 text-sm mt-1">Masukan atau pesan yang dikirim oleh pengunjung akan muncul di sini.</p>
    </UCard>
  </UContainer>
</template>
