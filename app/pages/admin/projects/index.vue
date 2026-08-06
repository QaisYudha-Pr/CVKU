<script setup lang="ts">
definePageMeta({ middleware: 'auth' })

const client = useSupabaseClient()

const { data: projects, refresh } = await useAsyncData('admin-projects', async () => {
  const { data, error } = await client
    .from('projects')
    .select('*')
    .order('created_at', { ascending: false })
  if (error) throw error
  return data || []
})

const columns = [
  { id: 'image', accessorKey: 'image', header: 'Gambar' },
  { id: 'title', accessorKey: 'title', header: 'Judul' },
  { id: 'slug', accessorKey: 'slug', header: 'Slug' },
  { id: 'tags', accessorKey: 'tags', header: 'Tags' },
  { id: 'created_at', accessorKey: 'created_at', header: 'Dibuat' },
  { id: 'actions', accessorKey: 'actions', header: 'Aksi' },
]

const deleteProject = async (id: number) => {
  if (!confirm('Yakin ingin menghapus project ini?')) return
  const { error } = await client.from('projects').delete().eq('id', id)
  if (!error) await refresh()
}
</script>

<template>
  <UContainer class="py-10 max-w-7xl mx-auto">
    <div class="flex flex-col md:flex-row justify-between items-center mb-8 gap-4">
      <div>
        <h1 class="text-4xl font-black tracking-tight">Admin – Projects</h1>
        <p class="text-gray-500 mt-1">Kelola portfolio project Anda.</p>
      </div>
      <UButton to="/admin/new" color="primary" icon="i-heroicons-plus" size="lg">
        Tambah Project
      </UButton>
    </div>

    <!-- Table -->
    <UCard v-if="projects && projects.length > 0" class="overflow-x-auto">
      <UTable :data="projects || []" :columns="columns">
        <!-- Image Cell -->
        <template #image-cell="{ row }">
          <div class="h-10 w-16 bg-gray-100 dark:bg-gray-800 rounded overflow-hidden border border-black/5 dark:border-white/10">
            <img v-if="row.original.image" :src="row.original.image" alt="Preview" class="h-full w-full object-cover" />
            <div v-else class="flex items-center justify-center w-full h-full">
              <UIcon name="i-heroicons-photo" class="w-5 h-5 text-gray-400" />
            </div>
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
        <!-- Tags Cell -->
        <template #tags-cell="{ row }">
          <div class="flex flex-wrap gap-1">
            <UBadge
              v-for="tag in (row.original.tags || [])"
              :key="tag"
              color="primary"
              variant="soft"
              size="xs"
            >{{ tag }}</UBadge>
          </div>
        </template>
        <!-- Created At Cell -->
        <template #created_at-cell="{ row }">
          <span class="text-sm text-gray-500">
            {{ row.original.created_at ? new Date(row.original.created_at).toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' }) : '-' }}
          </span>
        </template>
        <!-- Actions Cell -->
        <template #actions-cell="{ row }">
          <div class="flex gap-2">
            <UButton :to="`/admin/edit/${row.original.id}`" variant="ghost" icon="i-heroicons-pencil-square" color="gray" size="sm" />
            <UButton @click="deleteProject(row.original.id)" variant="ghost" icon="i-heroicons-trash" color="red" size="sm" />
          </div>
        </template>
      </UTable>
    </UCard>

    <!-- Empty State -->
    <UCard v-else class="text-center py-20">
      <UIcon name="i-heroicons-folder-open" class="w-16 h-16 text-gray-300 mx-auto mb-4" />
      <p class="text-gray-500 text-lg font-medium">Belum ada project</p>
      <p class="text-gray-400 text-sm mt-1">Tambahkan project pertama Anda!</p>
      <UButton to="/admin/new" color="primary" icon="i-heroicons-plus" class="mt-6">
        Tambah Project
      </UButton>
    </UCard>
  </UContainer>
</template>
