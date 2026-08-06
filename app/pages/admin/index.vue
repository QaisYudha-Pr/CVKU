<script setup lang="ts">
import { ref, computed } from 'vue'
import { useSupabaseClient, useToast } from '#imports'

definePageMeta({ middleware: 'auth' })

const client = useSupabaseClient()
const loading = ref(false)
const errorMessage = ref('')
const toast = useToast()

// Mengambil data project dari Supabase dengan Error Handling
const { data: projects, refresh } = await useAsyncData('admin-projects', async () => {
  loading.value = true
  const { data, error } = await client
    .from('projects')
    .select('*, image')
    .order('created_at', { ascending: false })
  loading.value = false
  if (error) {
    errorMessage.value = error.message
    toast.add({ title: 'Error', description: error.message, color: 'red' })
    return []
  }
  return data
})

// Menghitung ringkasan statistik secara dinamis
const stats = computed(() => ({
  total: projects.value?.length || 0,
  latestDate: projects.value?.[0]?.created_at 
    ? new Date(projects.value[0].created_at).toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' }) 
    : '-'
}))

// Fungsi untuk menghapus project
const deleteProject = async (id: number) => {
  if (!confirm('Yakin ingin menghapus project ini?')) return
  
  const { error } = await client.from('projects').delete().eq('id', id)
  if (!error) {
    await refresh()
  } else {
    alert('Gagal menghapus project: ' + error.message)
  }
}

// Fungsi untuk mentoggle status featured/star project
const toggleFeatured = async (project: any) => {
  const newStatus = !project.is_featured
  const { error } = await client.from('projects').update({ is_featured: newStatus }).eq('id', project.id)
  if (!error) {
    await refresh()
    toast.add({
      title: newStatus ? 'Disematkan!' : 'Batal Disematkan',
      description: newStatus ? 'Project akan muncul di Featured Works Halaman Utama.' : 'Project dihapus dari Featured Works.',
      color: newStatus ? 'green' : 'gray'
    })
  } else {
    toast.add({ title: 'Error', description: error.message, color: 'red' })
  }
}

// Konfigurasi Kolom Wajib TanStack Table (Nuxt UI v3)
const columns = [
  { id: 'is_featured', accessorKey: 'is_featured', header: 'Featured' },
  { id: 'image', accessorKey: 'image', header: 'Preview' },
  { id: 'title', accessorKey: 'title', header: 'Judul' },
  { id: 'slug', accessorKey: 'slug', header: 'Slug' },
  { id: 'created_at', accessorKey: 'created_at', header: 'Dibuat' },
  { id: 'actions', accessorKey: 'actions', header: 'Aksi' }
]
</script>

<template>
  <UContainer class="py-10 max-w-7xl mx-auto">
  <!-- Loading Spinner -->
  <UProgress v-if="loading" />
  <!-- Error Alert -->
  <UAlert v-if="errorMessage" title="Error" :description="errorMessage" color="red" class="mb-4" />
    <!-- Header Admin -->
    <div class="mb-10">
      <h1 class="text-4xl font-black tracking-tight">Admin Dashboard</h1>
      <p class="text-gray-500 mt-2">Selamat datang kembali! Berikut adalah ringkasan project Anda.</p>
    </div>
      
    <!-- Statistik Cards -->
    <div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-12">
      <UCard class="overflow-hidden group relative">
        <div class="absolute right-0 top-0 p-4 opacity-10 group-hover:scale-110 transition-transform">
          <UIcon name="i-heroicons-briefcase" class="w-24 h-24" />
        </div>
        <div class="relative z-10">
          <p class="text-sm font-bold text-gray-500 uppercase tracking-widest">Total Projects</p>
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

    <!-- Toolbar Atas Tabel -->
    <div class="flex flex-col md:flex-row justify-between items-center mb-6 gap-4">
      <h2 class="text-2xl font-bold flex items-center gap-2">
        <UIcon name="i-heroicons-list-bullet" class="text-primary" />
        Daftar Project
      </h2>
      <div class="flex gap-3 w-full md:w-auto">
        <UButton to="/admin/messages" color="purple" variant="soft" icon="i-heroicons-chat-bubble-bottom-center-text" size="lg" class="flex-1 md:flex-none">Pesan Pengunjung</UButton>
        <UButton to="/admin/settings" color="neutral" variant="soft" icon="i-heroicons-cog-6-tooth" size="lg" class="flex-1 md:flex-none">Settings</UButton>
        <UButton to="/admin/new" color="primary" icon="i-heroicons-plus" size="lg" class="flex-1 md:flex-none">Tambah Project</UButton>
      </div>
    </div>

    <!-- Tabel Data Proyek -->
    <UCard v-if="projects && projects.length" class="overflow-x-auto">
      <UTable :data="projects || []" :columns="columns">
        
        <!-- Custom Cell Featured Star -->
        <template #is_featured-cell="{ row }">
          <UButton
            variant="ghost"
            :color="row.original.is_featured ? 'yellow' : 'gray'"
            :icon="row.original.is_featured ? 'i-heroicons-star-20-solid' : 'i-heroicons-star'"
            size="xs"
            @click="toggleFeatured(row.original)"
          />
        </template>
        <template #image-cell="{ row }">
          <div class="h-10 w-16 bg-gray-105 dark:bg-gray-800 rounded overflow-hidden flex items-center justify-center border border-black/5 dark:border-white/10">
            <img v-if="row.original.image" :src="row.original.image" alt="Preview" class="h-full w-full object-cover" />
            <UIcon v-else name="i-heroicons-photo" class="w-5 h-5 text-gray-400" />
          </div>
        </template>

        <!-- Custom Cell Judul -->
        <template #title-cell="{ row }">
          <span class="font-medium text-gray-900 dark:text-white">{{ row.original.title }}</span>
        </template>

        <!-- Custom Cell Slug -->
        <template #slug-cell="{ row }">
          <span class="font-mono text-xs text-gray-500">{{ row.original.slug }}</span>
        </template>

        <!-- Custom Cell Tanggal (Format Nuxt UI v3 / TanStack) -->
        <template #created_at-cell="{ row }">
          <span class="text-sm text-gray-600 dark:text-gray-300">
            {{ row.original.created_at ? new Date(row.original.created_at).toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' }) : '-' }}
          </span>
        </template>

        <!-- Custom Cell Tombol Aksi (Format Nuxt UI v3 / TanStack) -->
        <template #actions-cell="{ row }">
          <div class="flex gap-2">
            <UButton :to="`/admin/edit/${row.original.id}`" variant="ghost" icon="i-heroicons-pencil-square" color="gray" />
            <UButton @click="deleteProject(row.original.id)" variant="ghost" icon="i-heroicons-trash" color="red" />
          </div>
        </template>
        
      </UTable>
    </UCard>
    
    <!-- State Ketika Data Kosong -->
    <UCard v-else class="text-center py-20">
      <p class="text-gray-500">Belum ada project atau gagal memuat data. Mulai tambah project pertama Anda!</p>
    </UCard>
  </UContainer>
</template>