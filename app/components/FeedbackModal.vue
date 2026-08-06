<script setup lang="ts">
import { ref, computed } from 'vue'

const props = defineProps<{
  modelValue: boolean
}>()

const emit = defineEmits<{
  'update:modelValue': [boolean]
  submitted: []
}>()

const client = useSupabaseClient()
const toast = useToast()

const isOpen = computed({
  get: () => props.modelValue,
  set: (val) => emit('update:modelValue', val)
})

const loading = ref(false)
const form = ref({
  name: '',
  email: '',
  message: '',
  rating: 5
})

import Swal from 'sweetalert2/dist/sweetalert2.js'

const submitFeedback = async () => {
  if (!form.value.message.trim()) {
    Swal.fire({
      title: 'Peringatan',
      text: 'Pesan masukan tidak boleh kosong.',
      icon: 'warning',
      confirmButtonColor: '#f59e0b'
    })
    return
  }

  try {
    loading.value = true
    const { error } = await client.from('guest_messages').insert([
      {
        name: form.value.name.trim() || 'Anonim',
        email: form.value.email.trim() || null,
        message: form.value.message.trim(),
        rating: form.value.rating
      }
    ])

    if (error) throw error

    isOpen.value = false

    Swal.fire({
      title: 'Terima Kasih! 🎉',
      text: 'Masukan & pesan Anda telah berhasil terkirim.',
      icon: 'success',
      confirmButtonColor: '#10b981'
    })

    form.value = { name: '', email: '', message: '', rating: 5 }
    emit('submitted')
  } catch (e: any) {
    Swal.fire({
      title: 'Gagal Mengirim!',
      text: e.message,
      icon: 'error',
      confirmButtonColor: '#ef4444'
    })
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <UModal v-model:open="isOpen" title="Kirim Masukan & Pendapat" class="sm:max-w-lg">
    <template #body>
      <form @submit.prevent="submitFeedback" class="space-y-4 pt-2">
        <UFormField label="Nama Anda" help="Opsional, kosongkan jika ingin anonim">
          <UInput v-model="form.name" placeholder="Contoh: Budi Santoso" icon="i-heroicons-user" class="w-full" />
        </UFormField>

        <UFormField label="Email" help="Opsional, untuk balasan jika diperlukan">
          <UInput v-model="form.email" type="email" placeholder="budi@example.com" icon="i-heroicons-envelope" class="w-full" />
        </UFormField>

        <UFormField label="Rating Website / Pengalaman" required>
          <div class="flex items-center gap-2 pt-1">
            <button
              v-for="star in 5"
              :key="star"
              type="button"
              class="p-1 text-2xl transition-transform hover:scale-125 focus:outline-none"
              @click="form.rating = star"
            >
              <UIcon
                :name="star <= form.rating ? 'i-heroicons-star-20-solid' : 'i-heroicons-star'"
                :class="star <= form.rating ? 'text-yellow-400' : 'text-gray-400'"
              />
            </button>
            <span class="text-sm font-bold ml-2 text-gray-500">({{ form.rating }}/5)</span>
          </div>
        </UFormField>

        <UFormField label="Pesan & Pendapat Anda" required>
          <UTextarea
            v-model="form.message"
            :rows="4"
            placeholder="Tuliskan masukan, kesan, pesan, atau ide Anda di sini..."
            class="w-full text-base"
            required
          />
        </UFormField>

        <div class="flex justify-end gap-3 pt-4">
          <UButton color="neutral" variant="soft" @click="isOpen = false">Batal</UButton>
          <UButton type="submit" color="primary" icon="i-heroicons-paper-airplane" :loading="loading" class="font-bold">
            Kirim Masukan
          </UButton>
        </div>
      </form>
    </template>
  </UModal>
</template>
