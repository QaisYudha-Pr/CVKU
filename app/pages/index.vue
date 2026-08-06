<script setup lang="ts">
import { reactive, watchEffect, computed } from 'vue'

type SiteSettings = {
  site_name?: string | null
  hero_title?: string | null
  hero_description?: string | null
  avatar_url?: string | null
  github_url?: string | null
  linkedin_url?: string | null
  twitter_url?: string | null
}

const client = useSupabaseClient()
const siteSettings = reactive<SiteSettings>({})

// Fetch site settings
const { data: settingsData } = await useAsyncData('site-settings', async () => {
  const { data } = await client.from('site_settings').select('*').eq('id', 1).single()
  return data as SiteSettings | null
})

watchEffect(() => {
  Object.assign(siteSettings, settingsData.value ?? {})
})

// Fetch top 3 featured projects (prioritizing starred/featured projects)
const { data: projects } = await useAsyncData('home-projects', async () => {
  const { data } = await client
    .from('projects')
    .select('*')
    .order('is_featured', { ascending: false })
    .order('created_at', { ascending: false })
    .limit(3)
  return data || []
})

const feedbackModalOpen = ref(false)

// Fetch approved visitor feedback messages for marquee display
const { data: guestFeedbacks, refresh: refreshFeedbacks } = await useAsyncData('guest-feedbacks-home', async () => {
  const { data } = await client
    .from('guest_messages')
    .select('*')
    .order('created_at', { ascending: false })
    .limit(10)
  return data || []
})

const stats = [
  { label: 'Technology', value: 'Nuxt 4', color: 'text-primary' },
  { label: 'Database', value: 'Supabase', color: 'text-emerald-500' },
  { label: 'Styling', value: 'Tailwind 4', color: 'text-sky-500' },
  { label: 'Deployment', value: 'Vercel', color: 'text-gray-900 dark:text-white' }
]
</script>

<template>
  <div class="min-h-screen bg-white text-gray-900 dark:bg-[#07090e] dark:text-white selection:bg-primary/30 selection:text-white font-sans transition-colors duration-300 overflow-x-hidden">
    <!-- Hero Section -->
    <section class="relative py-16 lg:py-28 flex items-center overflow-hidden">
      <!-- Background Effects & Grid Pattern -->
      <div class="absolute inset-0 z-0">
        <div class="absolute top-[-10%] left-[-10%] w-[500px] h-[500px] bg-primary/20 rounded-full blur-[140px] animate-pulse"></div>
        <div class="absolute bottom-[-10%] right-[-10%] w-[450px] h-[450px] bg-purple-600/15 rounded-full blur-[160px]"></div>
        <div class="absolute inset-0 bg-[radial-gradient(#ffffff0f_1px,transparent_1px)] [background-size:24px_24px] opacity-60"></div>
        <div class="absolute inset-0 bg-gradient-to-b from-transparent via-white/50 to-white dark:via-[#07090e]/50 dark:to-[#07090e] pointer-events-none"></div>
      </div>

      <UContainer class="relative z-10 w-full max-w-7xl">
        <div class="grid lg:grid-cols-12 gap-12 lg:gap-8 items-center">
          <!-- Left side: Text Content -->
          <div class="lg:col-span-7 space-y-8 text-left">
            <div class="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-primary/10 border border-primary/20 backdrop-blur-md shadow-xs">
              <span class="flex h-2 w-2 relative">
                <span class="animate-ping absolute inline-flex h-full w-full rounded-full bg-primary opacity-75"></span>
                <span class="relative inline-flex rounded-full h-2 w-2 bg-primary"></span>
              </span>
              <span class="text-xs font-bold uppercase tracking-widest text-primary">
                {{ siteSettings.hero_title || 'Fullstack Developer Portfolio' }}
              </span>
            </div>
            
            <div class="space-y-4">
              <h1 class="text-4xl sm:text-6xl lg:text-7xl font-black tracking-tight leading-[1.08] text-gray-950 dark:text-white">
                Membangun Pengalaman Digital yang <span class="text-transparent bg-clip-text bg-gradient-to-r from-primary via-purple-400 to-indigo-500">Luar Biasa.</span>
              </h1>
              <p class="text-lg sm:text-xl text-gray-600 dark:text-gray-300 leading-relaxed max-w-2xl font-normal">
                {{ siteSettings.hero_description || 'Selamat datang di portfolio profesional saya. Di sini Anda dapat mengeksplorasi berbagai proyek web modern yang telah saya kerjakan dengan teknologi mutakhir.' }}
              </p>
            </div>

            <!-- Action Buttons -->
            <div class="flex flex-col sm:flex-row items-stretch sm:items-center gap-3.5 pt-2">
              <UButton 
                to="/projects" 
                size="xl" 
                color="primary"
                icon="i-heroicons-sparkles"
                class="px-8 py-4 rounded-xl font-bold shadow-lg shadow-primary/25 hover:scale-105 transition-all text-white dark:text-gray-900 justify-center"
              >
                Lihat Portfolio
              </UButton>
              <UButton 
                size="xl" 
                color="neutral" 
                variant="outline"
                icon="i-heroicons-chat-bubble-left-right"
                class="px-7 py-4 rounded-xl font-semibold border-gray-300 dark:border-white/20 hover:bg-gray-100 dark:hover:bg-white/10 transition-all justify-center"
                @click="feedbackModalOpen = true"
              >
                Beri Masukan / Saran
              </UButton>
            </div>

            <!-- Social Links -->
            <div class="pt-2 flex flex-wrap items-center gap-3 sm:gap-4">
              <span class="text-xs font-bold text-gray-600 dark:text-gray-400 uppercase tracking-widest">Temukan Saya:</span>
              <div class="flex items-center gap-2">
                <UButton
                  v-if="siteSettings.github_url"
                  :to="siteSettings.github_url"
                  target="_blank"
                  icon="i-simple-icons-github"
                  color="neutral"
                  variant="ghost"
                  size="md"
                  class="rounded-xl border border-black/5 dark:border-white/10 hover:bg-black/5 dark:hover:bg-white/10"
                />
                <UButton
                  v-if="siteSettings.linkedin_url"
                  :to="siteSettings.linkedin_url"
                  target="_blank"
                  icon="i-simple-icons-linkedin"
                  color="neutral"
                  variant="ghost"
                  size="md"
                  class="rounded-xl border border-black/5 dark:border-white/10 hover:bg-black/5 dark:hover:bg-white/10"
                />
                <UButton
                  v-if="siteSettings.twitter_url"
                  :to="siteSettings.twitter_url"
                  target="_blank"
                  icon="i-simple-icons-x"
                  color="neutral"
                  variant="ghost"
                  size="md"
                  class="rounded-xl border border-black/5 dark:border-white/10 hover:bg-black/5 dark:hover:bg-white/10"
                />
              </div>
            </div>
          </div>

          <!-- Right side: Interactive Image/Graphic Frame -->
          <div class="lg:col-span-5 relative mt-8 lg:mt-0 max-w-sm sm:max-w-md mx-auto lg:max-w-none select-none">
            <div class="relative group">
              <!-- Glow Aura -->
              <div class="absolute -inset-1 bg-gradient-to-r from-primary via-purple-500 to-indigo-500 rounded-[2.8rem] blur-xl opacity-50 group-hover:opacity-85 transition-opacity duration-700 animate-pulse"></div>
              
              <!-- Floating Tech Badges Outside Frame -->
              <div class="absolute -top-3 -left-2 sm:-top-4 sm:-left-4 z-20 animate-float-slow">
                <div class="px-3 py-1 sm:px-3.5 sm:py-1.5 rounded-full bg-white/90 dark:bg-gray-900/90 backdrop-blur-xl border border-black/10 dark:border-white/15 text-[11px] sm:text-xs font-bold text-gray-900 dark:text-white shadow-xl flex items-center gap-1.5 sm:gap-2">
                  <UIcon name="i-simple-icons-nuxtdotjs" class="w-3.5 h-3.5 sm:w-4 sm:h-4 text-emerald-500" />
                  <span>Nuxt 3</span>
                </div>
              </div>

              <div class="absolute -top-2 -right-2 sm:-right-4 z-20 animate-float-delayed">
                <div class="px-3 py-1 sm:px-3.5 sm:py-1.5 rounded-full bg-white/90 dark:bg-gray-900/90 backdrop-blur-xl border border-black/10 dark:border-white/15 text-[11px] sm:text-xs font-bold text-gray-900 dark:text-white shadow-xl flex items-center gap-1.5 sm:gap-2">
                  <UIcon name="i-simple-icons-supabase" class="w-3.5 h-3.5 sm:w-4 sm:h-4 text-emerald-400" />
                  <span>Supabase</span>
                </div>
              </div>

              <div class="absolute top-1/2 -right-6 z-20 hidden sm:block animate-float-slow">
                <div class="px-3 py-1 rounded-full bg-white/90 dark:bg-gray-900/90 backdrop-blur-xl border border-black/10 dark:border-white/15 text-xs font-bold text-gray-900 dark:text-white shadow-xl flex items-center gap-2">
                  <UIcon name="i-simple-icons-tailwindcss" class="w-4 h-4 text-sky-400" />
                  <span>Tailwind 4</span>
                </div>
              </div>

              <!-- Main Frame Container -->
              <div class="relative aspect-4/5 rounded-[2.5rem] overflow-hidden border border-black/10 dark:border-white/15 bg-gray-900 shadow-2xl transition-transform duration-500 group-hover:scale-[1.01]">
                <img 
                  :src="siteSettings.avatar_url || '/avatar.svg'" 
                  alt="Profile"
                  class="w-full h-full object-cover transition-transform duration-1000 group-hover:scale-105"
                />
                
                <!-- Live Interactive Widget -->
                <div class="absolute bottom-4 left-4 right-4 p-4 rounded-2xl bg-white/90 dark:bg-black/80 backdrop-blur-xl border border-black/10 dark:border-white/15 shadow-2xl space-y-2">
                  <div class="flex items-center justify-between">
                    <div class="flex items-center gap-2">
                      <span class="flex h-2.5 w-2.5 relative">
                        <span class="animate-ping absolute inline-flex h-full w-full rounded-full bg-emerald-400 opacity-75"></span>
                        <span class="relative inline-flex rounded-full h-2.5 w-2.5 bg-emerald-500"></span>
                      </span>
                      <span class="text-xs font-extrabold tracking-wider text-gray-900 dark:text-white uppercase">Building Modern Web</span>
                    </div>
                    <span class="px-2.5 py-0.5 rounded-md bg-primary/10 text-primary text-[10px] font-black tracking-wider uppercase border border-primary/30">
                      FULLSTACK
                    </span>
                  </div>

                  <div class="flex items-center justify-between text-xs pt-1 border-t border-gray-200 dark:border-white/10">
                    <span class="text-gray-600 dark:text-gray-400 flex items-center gap-1">
                      <UIcon name="i-heroicons-map-pin" class="w-3.5 h-3.5 text-primary" /> Indonesia
                    </span>
                    <span class="text-gray-600 dark:text-gray-400 flex items-center gap-1 font-mono">
                      <UIcon name="i-heroicons-sparkles" class="w-3.5 h-3.5 text-yellow-500" /> Coffee & Code
                    </span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </UContainer>
    </section>

    <!-- Stats Section -->
    <div class="py-12 bg-gray-50/50 dark:bg-white/[0.02] border-y border-gray-200/80 dark:border-white/10 transition-colors duration-300">
      <UContainer class="max-w-7xl">
        <div class="grid grid-cols-2 md:grid-cols-4 gap-4 sm:gap-6">
          <div 
            v-for="stat in stats" 
            :key="stat.label" 
            class="p-4 sm:p-5 rounded-2xl bg-white dark:bg-white/5 border border-gray-200/80 dark:border-white/10 shadow-xs hover:border-primary/50 transition-all duration-300 group text-center"
          >
            <div class="text-2xl sm:text-4xl font-black mb-1 tracking-tight transition-transform duration-300 group-hover:scale-105" :class="stat.color">
              {{ stat.value }}
            </div>
            <div class="text-[10px] sm:text-[11px] text-gray-500 dark:text-gray-400 uppercase tracking-[0.2em] font-bold">{{ stat.label }}</div>
          </div>
        </div>
      </UContainer>
    </div>

    <!-- Visitor Feedback Carousel Section -->
    <div v-if="guestFeedbacks && guestFeedbacks.length > 0" class="py-14 bg-white dark:bg-[#07090e] border-b border-gray-200/80 dark:border-white/10">
      <UContainer class="max-w-7xl">
        <div class="flex flex-row items-center justify-between mb-8 gap-4">
          <div class="space-y-1">
            <div class="inline-flex items-center gap-1.5 text-primary text-xs font-bold uppercase tracking-widest">
              <UIcon name="i-heroicons-chat-bubble-left-right" class="w-4 h-4" />
              Testimoni Pengunjung
            </div>
            <h3 class="text-2xl sm:text-3xl font-black tracking-tight text-gray-900 dark:text-white">Apa Kata Pengunjung</h3>
          </div>
          <UButton 
            variant="soft" 
            color="primary" 
            icon="i-heroicons-plus-circle" 
            class="rounded-xl font-bold px-4 py-2.5 shadow-xs shrink-0"
            @click="feedbackModalOpen = true"
          >
            Tulis Masukan
          </UButton>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
          <div 
            v-for="item in guestFeedbacks.slice(0, 3)" 
            :key="item.id"
            class="p-6 rounded-2xl bg-gray-50/80 dark:bg-white/5 border border-gray-200/80 dark:border-white/10 shadow-sm space-y-4 relative group hover:-translate-y-1 transition-all duration-300"
          >
            <div class="flex items-center justify-between">
              <div class="flex items-center gap-3">
                <div class="w-9 h-9 rounded-full bg-primary/10 border border-primary/20 flex items-center justify-center text-primary font-black text-sm">
                  {{ (item.name || 'A').charAt(0).toUpperCase() }}
                </div>
                <div>
                  <span class="font-bold text-sm text-gray-900 dark:text-white block leading-snug">{{ item.name || 'Anonim' }}</span>
                  <span class="text-[10px] text-gray-500 uppercase tracking-wider font-semibold">Pengunjung</span>
                </div>
              </div>
              <div class="flex items-center text-yellow-400 text-xs">
                <UIcon v-for="star in (item.rating || 5)" :key="star" name="i-heroicons-star-20-solid" class="w-4 h-4" />
              </div>
            </div>
            <p class="text-sm text-gray-700 dark:text-gray-300 italic line-clamp-3 leading-relaxed font-normal">
              "{{ item.message }}"
            </p>
          </div>
        </div>
      </UContainer>
    </div>

    <!-- Infinite Tech Stack Marquee -->
    <div class="py-6 bg-white dark:bg-[#07090e] border-b border-gray-200 dark:border-white/5 overflow-hidden select-none">
      <div class="flex space-x-12 animate-marquee whitespace-nowrap opacity-85 hover:opacity-100 transition-opacity">
        <div v-for="i in 2" :key="i" class="flex space-x-12 items-center text-sm font-extrabold tracking-wider text-gray-800 dark:text-gray-200">
          <span class="flex items-center gap-2.5"><UIcon name="i-simple-icons-laravel" class="w-5 h-5 text-red-500" /> Laravel</span>
          <span class="text-primary">•</span>
          <span class="flex items-center gap-2.5"><UIcon name="i-simple-icons-nuxtdotjs" class="w-5 h-5 text-emerald-500" /> Nuxt 3</span>
          <span class="text-primary">•</span>
          <span class="flex items-center gap-2.5"><UIcon name="i-simple-icons-vuedotjs" class="w-5 h-5 text-emerald-400" /> Vue.js 3</span>
          <span class="text-primary">•</span>
          <span class="flex items-center gap-2.5"><UIcon name="i-simple-icons-typescript" class="w-5 h-5 text-blue-500" /> TypeScript</span>
          <span class="text-primary">•</span>
          <span class="flex items-center gap-2.5"><UIcon name="i-simple-icons-tailwindcss" class="w-5 h-5 text-sky-400" /> Tailwind CSS</span>
          <span class="text-primary">•</span>
          <span class="flex items-center gap-2.5"><UIcon name="i-simple-icons-supabase" class="w-5 h-5 text-emerald-500" /> Supabase</span>
          <span class="text-primary">•</span>
          <span class="flex items-center gap-2.5"><UIcon name="i-simple-icons-nodedotjs" class="w-5 h-5 text-green-500" /> Node.js</span>
          <span class="text-primary">•</span>
          <span class="flex items-center gap-2.5"><UIcon name="i-simple-icons-react" class="w-5 h-5 text-sky-500" /> React</span>
          <span class="text-primary">•</span>
          <span class="flex items-center gap-2.5"><UIcon name="i-simple-icons-postgresql" class="w-5 h-5 text-indigo-400" /> PostgreSQL</span>
          <span class="text-primary">•</span>
          <span class="flex items-center gap-2.5"><UIcon name="i-simple-icons-docker" class="w-5 h-5 text-blue-400" /> Docker</span>
          <span class="text-primary">•</span>
        </div>
      </div>
    </div>

    <!-- Featured Section -->
    <section class="py-24 bg-white dark:bg-[#07090e] transition-colors duration-300">
      <UContainer class="max-w-7xl">
        <div class="flex flex-col sm:flex-row justify-between items-start sm:items-end mb-14 gap-6">
          <div class="max-w-xl space-y-3 text-left">
            <div class="flex items-center gap-2 text-primary font-bold text-xs uppercase tracking-widest">
              <UIcon name="i-heroicons-rectangle-stack" class="w-4 h-4" />
              Featured Works
            </div>
            <h2 class="text-3xl sm:text-5xl font-black tracking-tight text-gray-950 dark:text-white">Selected Works.</h2>
            <p class="text-gray-600 dark:text-gray-400 text-base sm:text-lg">Koleksi project pilihan di mana fungsionalitas bertemu dengan keindahan estetika.</p>
          </div>
          <UButton to="/projects" variant="ghost" color="primary" icon="i-heroicons-arrow-long-right" trailing class="text-base font-bold hover:translate-x-1 transition-transform">
            Lihat Semua Project
          </UButton>
        </div>

        <!-- Project Grid -->
        <div v-if="projects && projects.length > 0" class="grid md:grid-cols-2 lg:grid-cols-3 gap-8">
          <NuxtLink 
            v-for="project in projects" 
            :key="project.id" 
            :to="`/projects/${project.slug}`"
            class="group relative aspect-[16/10] rounded-2xl overflow-hidden bg-gray-900 border border-gray-200 dark:border-white/10 hover:border-primary/60 transition-all duration-500 shadow-xl flex flex-col justify-end text-left hover:-translate-y-1.5"
          >
            <!-- Background Image -->
            <img 
              v-if="project.image" 
              :src="project.image" 
              :alt="project.title" 
              class="absolute inset-0 w-full h-full object-cover transition-transform duration-700 group-hover:scale-105 opacity-80 group-hover:opacity-100" 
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
        
        <div v-else class="text-center py-20 border border-dashed border-gray-200 dark:border-white/10 rounded-2xl bg-gray-50/50 dark:bg-white/5">
          <UIcon name="i-heroicons-briefcase" class="w-12 h-12 text-gray-400 mx-auto mb-4" />
          <p class="text-gray-500 dark:text-gray-400">Belum ada project yang dipublikasikan.</p>
        </div>
      </UContainer>
    </section>

    <!-- CTA Section -->
    <section class="py-24 bg-gray-50 dark:bg-[#07090e] relative transition-colors duration-300 overflow-hidden">
      <div class="absolute top-0 left-1/2 -translate-x-1/2 w-full h-px bg-gradient-to-r from-transparent via-primary/50 to-transparent"></div>
      <UContainer class="text-center space-y-8 relative z-10 max-w-4xl">
        <div class="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-primary/10 text-primary text-xs font-bold uppercase tracking-widest">
          <UIcon name="i-heroicons-chat-bubble-left-right" class="w-4 h-4" />
          Mari Berdiskusi
        </div>
        <h2 class="text-4xl sm:text-5xl md:text-6xl font-black leading-tight text-gray-900 dark:text-white">
          Punya ide atau project besar selanjutnya?
        </h2>
        <p class="text-gray-600 dark:text-gray-400 text-lg max-w-2xl mx-auto">
          Saya siap membantu mengubah visi digital Anda menjadi aplikasi web berkinerja tinggi.
        </p>
        <div class="pt-4 flex flex-wrap justify-center gap-4">
          <UButton 
            to="/about" 
            size="xl" 
            color="primary"
            icon="i-heroicons-paper-airplane"
            class="px-10 py-5 rounded-xl text-lg font-bold shadow-xl shadow-primary/25 hover:scale-105 transition-all text-white dark:text-gray-900"
          >
            Hubungi Saya
          </UButton>
          <UButton 
            size="xl" 
            color="neutral" 
            variant="soft"
            icon="i-heroicons-chat-bubble-bottom-center-text"
            class="px-8 py-5 rounded-xl text-lg font-bold hover:scale-105 transition-all"
            @click="feedbackModalOpen = true"
          >
            Beri Masukan / Saran
          </UButton>
        </div>
      </UContainer>
    </section>

    <!-- Feedback Modal Component -->
    <FeedbackModal v-model="feedbackModalOpen" @submitted="refreshFeedbacks" />
  </div>
</template>

<style scoped>
@keyframes marquee {
  0% { transform: translateX(0%); }
  100% { transform: translateX(-50%); }
}
.animate-marquee {
  display: flex;
  width: 200%;
  animation: marquee 25s linear infinite;
}
.animate-marquee:hover {
  animation-play-state: paused;
}

@keyframes floatSlow {
  0%, 100% { transform: translateY(0px); }
  50% { transform: translateY(-8px); }
}
@keyframes floatDelayed {
  0%, 100% { transform: translateY(-6px); }
  50% { transform: translateY(2px); }
}

.animate-float-slow {
  animation: floatSlow 4s ease-in-out infinite;
}
.animate-float-delayed {
  animation: floatDelayed 5s ease-in-out infinite 1s;
}
</style>
