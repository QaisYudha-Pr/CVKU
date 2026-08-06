<script setup lang="ts">
import { ref, computed } from 'vue'
import { useSupabaseClient, useToast } from '#imports'

// UI components from Nuxt UI
const client = useSupabaseClient()
const toast = useToast()

const loading = ref(false)
const errorMessage = ref('')

// Fetch articles from Supabase
const { data: articles, refresh } = await useAsyncData('admin-articles', async () => {
  loading.value = true
  const { data, error } = await client
    .from('articles')
    .select('*')
    .order('created_at', { ascending: false })
  loading.value = false
  if (error) {
    errorMessage.value = error.message
    toast.add({ title: 'Error', description: error.message, color: 'red' })
    return []
  }
  return data
})

// Table column definitions for TanStack / Nuxt UI Table
const columns = [
  { id: 'thumbnail', accessorKey: 'thumbnail', header: 'Gambar' },
  { id: 'title', accessorKey: 'title', header: 'Judul' },
  { id: 'slug', accessorKey: 'slug', header: 'Slug' },
  { id: 'created_at', accessorKey: 'created_at', header: 'Dibuat' },
  { id: 'actions', accessorKey: 'actions', header: 'Aksi' },
]

// Delete article helper
const deleteArticle = async (id: number) => {
  if (!confirm('Yakin ingin menghapus artikel ini?')) return
  const { error } = await client.from('articles').delete().eq('id', id)
  if (!error) {
    toast.add({ title: 'Berhasil', description: 'Artikel dihapus', color: 'green' })
    await refresh()
  } else {
    toast.add({ title: 'Error', description: error.message, color: 'red' })
  }
}

// Statistics
const stats = computed(() => ({
  total: articles.value?.length || 0,
  latestDate: articles.value?.[0]?.created_at
    ? new Date(articles.value[0].created_at).toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' })
    : '-',
}))
</script>

<template>
  <UContainer class="py-10 max-w-7xl mx-auto">
    <!-- Loading & Error -->
    <UProgress v-if="loading" />
    <UAlert v-if="errorMessage" title="Error" :description="errorMessage" color="red" class="mb-4" />

    <!-- Header -->
    <div class="mb-10">
      <h1 class="text-4xl font-black tracking-tight">Admin – Artikel</h1>
      <p class="text-gray-500 mt-2">Kelola artikel blog Anda.</p>
    </div>

    <!-- Statistics Cards -->
    <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-12">
      <UCard class="overflow-hidden group relative">
        <div class="absolute right-0 top-0 p-4 opacity-10 group-hover:scale-110 transition-transform">
          <UIcon name="i-heroicons-document-text" class="w-24 h-24" />
        </div>
        <div class="relative z-10">
          <p class="text-sm font-bold text-gray-500 uppercase tracking-widest">Total Artikel</p>
          <div class="text-5xl font-black text-primary mt-1">{{ stats.total }}</div>
        </div>
      </UCard>

      <UCard class="overflow-hidden group relative border-l-4 border-purple-500">
        <div class="absolute right-0 top-0 p-4 opacity-10 group-hover:scale-110 transition-transform">
          <UIcon name="i-heroicons-calendar" class="w-24 h-24" />
        </div>
        <div class="relative z-10">
          <p class="text-sm font-bold text-gray-500 uppercase tracking-widest">Update Terakhir</p>
          <div class="text-3xl font-black text-gray-900 dark:text-white mt-2">{{ stats.latestDate }}</div>
        </div>
      </UCard>
    </div>

    <!-- Toolbar -->
    <div class="flex flex-col md:flex-row justify-between items-center mb-6 gap-4">
      <h2 class="text-2xl font-bold flex items-center gap-2">
        <UIcon name="i-heroicons-clipboard-document-list" class="text-primary" /> Daftar Artikel
      </h2>
      <UButton to="/admin/articles/new" color="primary" icon="i-heroicons-plus" size="lg" class="flex-1 md:flex-none">
        Buat Artikel
      </UButton>
    </div>

    <!-- Table -->
    <UCard v-if="articles && articles.length > 0" class="overflow-x-auto">
      <UTable :rows="articles || []" :columns="columns">
        <!-- Thumbnail Cell -->
        <template #thumbnail-cell="{ row }">
          <div class="h-10 w-16 bg-gray-105 dark:bg-gray-800 rounded overflow-hidden flex items-center justify-center border border-black/5 dark:border-white/10">
            <img v-if="row.original.thumbnail" :src="row.original.thumbnail" alt="Preview" class="h-full w-full object-cover" />
            <UIcon v-else name="i-heroicons-photo" class="w-5 h-5 text-gray-400" />
          </div>
        </template>
        <!-- Title Cell -->
        <template #title-cell="{ row }">
          <span class="font-medium text-gray-900 dark:text-white">{{ row.original.title }}</span>
        </template>
        <!-- Slug Cell -->
        <template #slug-cell="{ row }">
          <span class="font-mono text-xs text-gray-500">{{ row.original.slug }}</span>
        </template>
        <!-- Created At Cell -->
        <template #created_at-cell="{ row }">
          <span class="text-sm text-gray-600 dark:text-gray-300">
            {{ row.original.created_at ? new Date(row.original.created_at).toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' }) : '-' }}
          </span>
        </template>
        <!-- Actions Cell -->
        <template #actions-cell="{ row }">
          <div class="flex gap-2">
            <UButton :to="`/admin/articles/edit/${row.original.id}`" variant="ghost" icon="i-heroicons-pencil-square" color="gray" />
            <UButton @click="deleteArticle(row.original.id)" variant="ghost" icon="i-heroicons-trash" color="red" />
          </div>
        </template>
      </UTable>
    </UCard>
    <UCard v-else class="text-center py-20">
      <p class="text-gray-500">Belum ada artikel atau gagal memuat data. Buat artikel pertama Anda!</p>
    </UCard>
  </UContainer>
</template>
