<script setup lang="ts">
import { reactive, watchEffect } from 'vue'

type SiteSettings = {
  site_name?: string | null
  hero_title?: string | null
  hero_description?: string | null
  avatar_url?: string | null
  github_url?: string | null
  linkedin_url?: string | null
  twitter_url?: string | null
  about_title?: string | null
  about_description?: string | null
  about_skills?: string[] | null
}

const client = useSupabaseClient()
const siteSettings = reactive<SiteSettings>({})

// Fetch site settings
const { data: settingsData } = await useAsyncData('site-settings-about', async () => {
  const { data } = await client.from('site_settings').select('*').eq('id', 1).single()
  return data as SiteSettings | null
})

watchEffect(() => {
  Object.assign(siteSettings, settingsData.value ?? {})
})

// Fetch featured projects for About section
const { data: projects } = await useAsyncData('projects-about', async () => {
  const { data } = await client
    .from('projects')
    .select('*')
    .order('is_featured', { ascending: false })
    .order('created_at', { ascending: false })
    .limit(3)
  return data || []
})

const defaultSkills = [
  'Laravel', 'Nuxt 3', 'Vue.js', 'TypeScript', 
  'Tailwind CSS', 'Supabase', 'REST API', 'PostgreSQL'
]

const skillIconMap: Record<string, { icon: string; color: string }> = {
  'laravel': { icon: 'i-simple-icons-laravel', color: 'text-red-500' },
  'nuxt': { icon: 'i-simple-icons-nuxtdotjs', color: 'text-emerald-500' },
  'nuxt 3': { icon: 'i-simple-icons-nuxtdotjs', color: 'text-emerald-500' },
  'vue': { icon: 'i-simple-icons-vuedotjs', color: 'text-emerald-400' },
  'vue.js': { icon: 'i-simple-icons-vuedotjs', color: 'text-emerald-400' },
  'typescript': { icon: 'i-simple-icons-typescript', color: 'text-blue-500' },
  'tailwind': { icon: 'i-simple-icons-tailwindcss', color: 'text-sky-400' },
  'tailwind css': { icon: 'i-simple-icons-tailwindcss', color: 'text-sky-400' },
  'supabase': { icon: 'i-simple-icons-supabase', color: 'text-emerald-500' },
  'react': { icon: 'i-simple-icons-react', color: 'text-sky-500' },
  'node.js': { icon: 'i-simple-icons-nodedotjs', color: 'text-green-500' },
  'node': { icon: 'i-simple-icons-nodedotjs', color: 'text-green-500' },
  'postgresql': { icon: 'i-simple-icons-postgresql', color: 'text-indigo-400' },
  'postgres': { icon: 'i-simple-icons-postgresql', color: 'text-indigo-400' },
  'docker': { icon: 'i-simple-icons-docker', color: 'text-blue-400' }
}

const getSkillMeta = (skillName: string) => {
  const key = skillName.toLowerCase().trim()
  return skillIconMap[key] || { icon: 'i-heroicons-check-circle', color: 'text-primary' }
}
</script>

<template>
  <div class="min-h-screen bg-white text-gray-900 dark:bg-[#0a0a0c] dark:text-white transition-colors duration-300">
    <UContainer class="py-16 sm:py-24 max-w-7xl">
      <div class="grid grid-cols-1 md:grid-cols-12 gap-12 items-center">
        <!-- Content Left -->
        <div class="md:col-span-7 space-y-6 text-left">
          <div class="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-primary/10 text-primary text-xs font-bold uppercase tracking-widest">
            <UIcon name="i-heroicons-user" class="w-4 h-4" />
            {{ siteSettings.about_title || 'Tentang Saya' }}
          </div>

          <h1 class="text-4xl sm:text-5xl font-black tracking-tight leading-tight">
            Hallo, Saya <span class="text-transparent bg-clip-text bg-gradient-to-r from-primary via-purple-400 to-indigo-500">{{ siteSettings.site_name || 'Qais Yudha' }}</span>
          </h1>

          <p class="text-lg text-gray-600 dark:text-gray-300 leading-relaxed">
            {{ siteSettings.about_description || siteSettings.hero_description || 'Saya adalah seorang developer yang passionate dalam membangun aplikasi web modern dengan teknologi terkini.' }}
          </p>
          
          <div>
            <h3 class="text-xl font-bold mb-4 flex items-center gap-2">
              <UIcon name="i-heroicons-cpu-chip" class="text-primary w-5 h-5" />
              Keahlian Utama
            </h3>
            <div class="grid grid-cols-2 sm:grid-cols-4 gap-2.5 sm:gap-3">
              <div 
                v-for="skill in (siteSettings.about_skills?.length ? siteSettings.about_skills : defaultSkills)" 
                :key="skill" 
                class="flex items-center gap-2.5 p-2.5 sm:p-3 rounded-xl bg-gray-50 dark:bg-white/5 border border-gray-200 dark:border-white/10 text-xs sm:text-sm font-bold shadow-xs hover:scale-[1.02] transition-transform"
              >
                <UIcon :name="getSkillMeta(skill).icon" :class="[getSkillMeta(skill).color, 'w-4 h-4 sm:w-5 sm:h-5 shrink-0']" />
                <span class="truncate">{{ skill }}</span>
              </div>
            </div>
          </div>

          <div v-if="siteSettings.github_url || siteSettings.linkedin_url" class="flex flex-col sm:flex-row gap-3 pt-4">
            <UButton
              v-if="siteSettings.github_url"
              :to="siteSettings.github_url"
              target="_blank"
              color="neutral"
              variant="outline"
              icon="i-simple-icons-github"
              class="rounded-xl px-6 justify-center py-3"
            >
              GitHub Profile
            </UButton>
            <UButton
              v-if="siteSettings.linkedin_url"
              :to="siteSettings.linkedin_url"
              target="_blank"
              color="neutral"
              variant="outline"
              icon="i-simple-icons-linkedin"
              class="rounded-xl px-6 justify-center py-3"
            >
              LinkedIn Profile
            </UButton>
          </div>
        </div>

        <!-- Avatar Right -->
        <div class="md:col-span-5 relative max-w-md mx-auto w-full">
          <div class="relative group">
            <div class="absolute inset-0 bg-gradient-to-tr from-primary/30 to-purple-600/30 blur-[80px] rounded-full"></div>
            
            <div class="relative aspect-square rounded-[2rem] overflow-hidden border border-black/10 dark:border-white/15 bg-gray-900 shadow-2xl">
              <img 
                :src="siteSettings.avatar_url || '/avatar.svg'" 
                alt="Profile"
                class="w-full h-full object-cover transition-transform duration-700 group-hover:scale-105"
              />
              
              <div class="absolute bottom-4 left-4 right-4 p-4 rounded-xl bg-black/80 backdrop-blur-md border border-white/10 text-center">
                <div class="text-white text-sm font-bold">Full Stack Engineer</div>
                <div class="text-xs text-gray-400 mt-0.5">Creating High Performance Web Apps</div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Featured Projects Section -->
      <div v-if="projects && projects.length > 0" class="mt-28">
        <div class="text-center max-w-2xl mx-auto space-y-3 mb-12">
          <h2 class="text-3xl sm:text-4xl font-black tracking-tight">Featured Projects</h2>
          <p class="text-gray-600 dark:text-gray-400">Project terpilih yang telah dipublikasikan di portfolio.</p>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
          <NuxtLink
            v-for="project in projects"
            :key="project.id"
            :to="`/projects/${project.slug}`"
            class="group relative aspect-[16/10] rounded-2xl overflow-hidden bg-gray-900 border border-gray-200 dark:border-white/10 hover:border-primary/60 transition-all duration-500 shadow-xl flex flex-col justify-end text-left hover:-translate-y-1.5"
          >
            <img 
              v-if="project.image" 
              :src="project.image" 
              :alt="project.title" 
              class="absolute inset-0 w-full h-full object-cover transition-transform duration-700 group-hover:scale-105 opacity-80 group-hover:opacity-100" 
            />
            <div v-else class="absolute inset-0 bg-gradient-to-br from-gray-800 to-gray-950 flex items-center justify-center">
              <UIcon name="i-heroicons-photo" class="w-12 h-12 text-gray-600" />
            </div>

            <div class="absolute inset-0 bg-gradient-to-t from-black/95 via-black/50 to-transparent"></div>
            
            <div class="relative z-10 p-6 space-y-2">
              <div class="flex flex-wrap gap-1.5">
                <span 
                  v-for="tag in (project.tags || []).slice(0, 3)" 
                  :key="tag" 
                  class="text-[10px] uppercase tracking-wider font-bold bg-white/20 text-white px-2.5 py-0.5 rounded-md backdrop-blur-md border border-white/10"
                >
                  {{ tag }}
                </span>
              </div>
              <h3 class="text-lg font-bold text-white group-hover:text-primary transition-colors leading-snug">{{ project.title }}</h3>
              <p class="text-xs text-gray-300 line-clamp-2 leading-relaxed font-normal">{{ project.description }}</p>
            </div>
          </NuxtLink>
        </div>
      </div>
    </UContainer>
  </div>
</template>

<style scoped>
.prose {
  color: #374151;
}

.dark .prose {
  color: #d1d5db;
}

h3 {
  color: #111827;
}

.dark h3 {
  color: #ffffff;
}
</style>
