<script setup lang="ts">
const route = useRoute()
const client = useSupabaseClient()
const slug = route.params.slug[0]

const { data: project } = await useAsyncData('project-' + slug, async () => {
  const { data } = await client
    .from('projects')
    .select('*')
    .eq('slug', slug)
    .single()
  return data
})

const { data: relatedProjects } = await useAsyncData('related-projects-' + slug, async () => {
  if (!project.value) return []
  
  const { data } = await client
    .from('projects')
    .select('*')
    .neq('id', project.value.id)
    .limit(3)
  return data || []
})
</script>

<template>
  <div v-if="project" class="min-h-screen bg-white text-gray-900 dark:bg-[#0a0a0c] dark:text-white transition-colors duration-300">
    <!-- Hero Banner Image -->
    <div v-if="project.image" class="w-full h-80 sm:h-96 md:h-[450px] overflow-hidden relative group">
      <img :src="project.image" :alt="project.title" class="w-full h-full object-cover" />
      <div class="absolute inset-0 bg-gradient-to-t from-[#0a0a0c] via-black/40 to-transparent"></div>
    </div>

    <!-- Content -->
    <UContainer class="py-12 max-w-4xl relative z-10">
      <UButton to="/projects" variant="ghost" color="primary" icon="i-heroicons-arrow-left" class="mb-8 font-semibold">
        Kembali ke Daftar Project
      </UButton>

      <header class="mb-10 text-left">
        <div v-if="project.tags?.length" class="flex flex-wrap gap-2 mb-4">
          <UBadge v-for="tag in project.tags" :key="tag" variant="soft" color="primary" class="rounded-lg font-bold">
            {{ tag }}
          </UBadge>
        </div>

        <h1 class="text-4xl sm:text-5xl font-black tracking-tight mb-4">{{ project.title }}</h1>
        <p class="text-lg sm:text-xl text-gray-600 dark:text-gray-300 leading-relaxed mb-6">{{ project.description }}</p>

        <!-- Action Buttons -->
        <div class="flex flex-wrap gap-4">
          <UButton
            v-if="project.link"
            :to="project.link"
            target="_blank"
            color="primary"
            size="xl"
            icon="i-heroicons-arrow-top-right-on-square"
            class="px-8 rounded-xl font-bold shadow-lg shadow-primary/20"
          >
            Kunjungi Live Demo
          </UButton>
        </div>
      </header>

      <!-- Content Markdown Card -->
      <UCard class="mb-16 bg-gray-50 dark:bg-white/5 border border-gray-200 dark:border-white/10 rounded-2xl p-2 sm:p-4">
        <div class="prose dark:prose-invert max-w-none text-gray-800 dark:text-gray-200 leading-relaxed">
          <p v-if="project.content" class="whitespace-pre-wrap text-base sm:text-lg">{{ project.content }}</p>
          <div v-else class="text-gray-400 italic py-6 text-center">Belum ada deskripsi detail untuk project ini.</div>
        </div>
      </UCard>

      <!-- Related Projects -->
      <div v-if="relatedProjects?.length">
        <h2 class="text-3xl font-black tracking-tight mb-8">Proyek Lainnya</h2>
        <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
          <NuxtLink
            v-for="related in relatedProjects"
            :key="related.id"
            :to="`/projects/${related.slug}`"
            class="group relative aspect-[16/10] rounded-2xl overflow-hidden bg-gray-900 border border-gray-200 dark:border-white/10 hover:border-primary/60 transition-all duration-500 shadow-xl flex flex-col justify-end text-left hover:-translate-y-1.5"
          >
            <img
              v-if="related.image"
              :src="related.image"
              :alt="related.title"
              class="absolute inset-0 w-full h-full object-cover transition-transform duration-700 group-hover:scale-105 opacity-80 group-hover:opacity-100"
            />
            <div v-else class="absolute inset-0 bg-gradient-to-br from-gray-800 to-gray-950 flex items-center justify-center">
              <UIcon name="i-heroicons-photo" class="w-10 h-10 text-gray-600" />
            </div>

            <div class="absolute inset-0 bg-gradient-to-t from-black/95 via-black/50 to-transparent"></div>

            <div class="relative z-10 p-5 space-y-1.5">
              <h3 class="font-bold text-white group-hover:text-primary transition-colors text-base leading-snug">{{ related.title }}</h3>
              <p class="text-xs text-gray-300 line-clamp-2 leading-relaxed font-normal">{{ related.description }}</p>
            </div>
          </NuxtLink>
        </div>
      </div>
    </UContainer>
  </div>

  <div v-else class="py-24 text-center min-h-screen bg-white dark:bg-[#0a0a0c] text-gray-900 dark:text-white">
    <UIcon name="i-heroicons-exclamation-triangle" class="w-16 h-16 mx-auto text-yellow-500 mb-4" />
    <h1 class="text-3xl font-black mb-2">Project Tidak Ditemukan</h1>
    <p class="text-gray-500 mb-6 max-w-md mx-auto">Pastikan slug "{{ slug }}" sudah terdaftar di Supabase CMS.</p>
    <UButton to="/projects" color="primary" size="lg" class="rounded-xl font-bold">Lihat Daftar Project</UButton>
  </div>
</template>
