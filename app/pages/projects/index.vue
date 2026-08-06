<script setup lang="ts">
const client = useSupabaseClient()
const searchQuery = ref('')
const selectedTags = ref<string[]>([])

const { data: projects } = await useAsyncData('projects-supabase', async () => {
  const { data } = await client
    .from('projects')
    .select('*')
    .order('created_at', { ascending: false })
  return data
})

const allTags = computed(() => {
  const tags = new Set<string>()
  projects.value?.forEach(p => {
    p.tags?.forEach(t => tags.add(t))
  })
  return Array.from(tags).sort()
})

const filteredProjects = computed(() => {
  if (!projects.value) return []
  
  return projects.value.filter(project => {
    const matchesSearch = !searchQuery.value || 
      project.title.toLowerCase().includes(searchQuery.value.toLowerCase()) ||
      project.description?.toLowerCase().includes(searchQuery.value.toLowerCase())
    
    const matchesTags = selectedTags.value.length === 0 || 
      selectedTags.value.some(tag => project.tags?.includes(tag))
    
    return matchesSearch && matchesTags
  })
})
</script>

<template>
  <div class="min-h-screen bg-white text-gray-900 dark:bg-[#0a0a0c] dark:text-white transition-colors duration-300">
    <UContainer class="py-16 max-w-7xl">
      <header class="mb-12 text-left">
        <div class="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-primary/10 text-primary text-xs font-bold uppercase tracking-widest mb-3">
          <UIcon name="i-heroicons-briefcase" class="w-4 h-4" />
          Karya & Proyek
        </div>
        <h1 class="text-4xl sm:text-5xl font-black tracking-tight mb-3">Portfolio Project</h1>
        <p class="text-gray-600 dark:text-gray-400 text-lg max-w-2xl">Semua daftar project pilihan yang dikelola secara realtime melalui CMS Supabase.</p>
      </header>

      <!-- Search & Filter -->
      <div class="mb-10 space-y-4">
        <UInput
          v-model="searchQuery"
          placeholder="Cari berdasarkan judul atau deskripsi project..."
          icon="i-heroicons-magnifying-glass"
          size="xl"
          class="w-full max-w-xl"
        />
        
        <div v-if="allTags.length > 0" class="flex flex-wrap items-center gap-2 pt-2">
          <span class="text-xs font-bold text-gray-500 uppercase tracking-wider mr-1">Kategori:</span>
          <UButton
            v-for="tag in allTags"
            :key="tag"
            :color="selectedTags.includes(tag) ? 'primary' : 'neutral'"
            :variant="selectedTags.includes(tag) ? 'solid' : 'outline'"
            size="sm"
            class="rounded-xl font-semibold transition-transform hover:scale-105"
            @click="selectedTags.includes(tag) ? selectedTags.splice(selectedTags.indexOf(tag), 1) : selectedTags.push(tag)"
          >
            {{ tag }}
          </UButton>
        </div>
      </div>

      <!-- Projects Grid -->
      <div v-if="filteredProjects && filteredProjects.length > 0" class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
        <NuxtLink 
          v-for="project in filteredProjects" 
          :key="project.id" 
          :to="`/projects/${project.slug}`"
          class="group relative aspect-[16/10] rounded-2xl overflow-hidden bg-gray-900 border border-gray-200 dark:border-white/10 hover:border-primary/60 transition-all duration-500 shadow-xl flex flex-col justify-end text-left hover:-translate-y-1.5"
        >
          <!-- Background Image -->
          <img 
            v-if="project.image" 
            :src="project.image" 
            :alt="project.title" 
            class="absolute inset-0 w-full h-full object-cover transition-transform duration-700 group-hover:scale-105 opacity-85 group-hover:opacity-100" 
          />
          <div v-else class="absolute inset-0 bg-gradient-to-br from-gray-800 to-gray-950 flex items-center justify-center">
            <UIcon name="i-heroicons-photo" class="w-12 h-12 text-gray-600" />
          </div>

          <!-- Gradient Overlay -->
          <div class="absolute inset-0 bg-gradient-to-t from-black/95 via-black/50 to-transparent"></div>

          <!-- Hover Action Icon -->
          <div class="absolute top-4 right-4 w-9 h-9 rounded-full bg-black/60 backdrop-blur-md border border-white/20 flex items-center justify-center opacity-0 group-hover:opacity-100 transition-all duration-300 group-hover:scale-110">
            <UIcon name="i-heroicons-arrow-up-right" class="w-5 h-5 text-white" />
          </div>
          
          <div class="relative z-10 p-6 space-y-2.5">
            <div class="flex flex-wrap gap-1.5">
              <span 
                v-for="tag in (project.tags || []).slice(0, 3)" 
                :key="tag" 
                class="text-[10px] uppercase tracking-wider font-bold bg-white/20 text-white px-2.5 py-0.5 rounded-md backdrop-blur-md border border-white/10"
              >
                {{ tag }}
              </span>
            </div>
            <h3 class="text-xl font-bold text-white group-hover:text-primary transition-colors leading-snug">{{ project.title }}</h3>
            <p class="text-xs text-gray-300 line-clamp-2 leading-relaxed font-normal">{{ project.description }}</p>
          </div>
        </NuxtLink>
      </div>
      
      <div v-else class="text-center py-20 bg-gray-50 dark:bg-white/5 rounded-2xl border-2 border-dashed border-gray-200 dark:border-white/10">
        <UIcon name="i-heroicons-magnifying-glass" class="w-12 h-12 mx-auto text-gray-400 mb-4" />
        <p class="text-gray-500 font-medium">Tidak ada project yang cocok dengan pencarian Anda.</p>
      </div>
    </UContainer>
  </div>
</template>
