<script setup lang="ts">
import { computed } from 'vue'

const user = useSupabaseUser()
const client = useSupabaseClient()
const router = useRouter()
const route = useRoute()
const colorMode = useColorMode()

const { data: settings } = await useAsyncData('site-settings-nav', async () => {
  const { data } = await client.from('site_settings').select('*').eq('id', 1).single()
  return data
})

const isDark = computed(() => colorMode.value === 'dark')
const toggleTheme = () => {
  colorMode.preference = colorMode.value === 'dark' ? 'light' : 'dark'
}

const navItems = [
  { label: 'Home', to: '/' },
  { label: 'Projects', to: '/projects' },
  { label: 'About', to: '/about' }
]

const handleLogout = async () => {
  await client.auth.signOut()
  router.push('/')
}
</script>

<template>
  <header class="sticky top-0 z-50 bg-white/80 dark:bg-[#07090e]/80 backdrop-blur-xl border-b border-gray-200/80 dark:border-white/10 transition-colors duration-300">
    <UContainer class="max-w-7xl">
      <div class="flex items-center justify-between h-16 sm:h-20">
        <!-- Logo / Brand -->
        <NuxtLink to="/" class="flex items-center gap-2.5 group">
          <img 
            v-if="settings?.logo_url || settings?.site_logo" 
            :src="settings.logo_url || settings.site_logo" 
            :alt="settings?.site_name || 'Logo'"
            class="w-9 h-9 object-cover rounded-xl border border-primary/30 group-hover:scale-105 transition-transform"
          />
          <div v-else class="w-9 h-9 rounded-xl bg-primary/10 border border-primary/30 flex items-center justify-center text-primary group-hover:scale-105 transition-transform">
            <UIcon name="i-heroicons-code-bracket" class="w-5 h-5 font-bold" />
          </div>
          <span class="font-black text-xl tracking-tight text-gray-900 dark:text-white group-hover:text-primary transition-colors">
            {{ settings?.site_name || 'CVQais' }}
          </span>
        </NuxtLink>

        <!-- Navigation Links -->
        <nav class="hidden md:flex items-center gap-1">
          <NuxtLink
            v-for="item in navItems"
            :key="item.to"
            :to="item.to"
            class="px-4 py-2 rounded-xl text-sm font-semibold transition-all duration-200"
            :class="[
              route.path === item.to || (item.to !== '/' && route.path.startsWith(item.to))
                ? 'text-primary bg-primary/10 border border-primary/20 shadow-xs'
                : 'text-gray-600 dark:text-gray-400 hover:text-gray-900 dark:hover:text-white hover:bg-gray-100 dark:hover:bg-white/5'
            ]"
          >
            {{ item.label }}
          </NuxtLink>
        </nav>

        <!-- Right Side: Auth & Theme Toggle -->
        <div class="flex items-center gap-3">
          <ClientOnly>
            <UButton
              :icon="isDark ? 'i-heroicons-moon' : 'i-heroicons-sun'"
              color="neutral"
              variant="ghost"
              size="md"
              class="rounded-xl border border-black/5 dark:border-white/10 hover:bg-black/5 dark:hover:bg-white/10"
              @click="toggleTheme"
            />
          </ClientOnly>

          <template v-if="user">
            <UButton
              to="/admin"
              color="primary"
              variant="soft"
              size="sm"
              icon="i-heroicons-squares-2x2"
              class="font-bold rounded-xl"
            >
              Dashboard
            </UButton>
            <UButton
              @click="handleLogout"
              color="red"
              variant="ghost"
              size="sm"
              icon="i-heroicons-arrow-right-start-on-rectangle"
              class="rounded-xl"
            >
              Logout
            </UButton>
          </template>
          <template v-else>
            <UButton
              to="/login"
              color="neutral"
              variant="outline"
              size="sm"
              icon="i-heroicons-arrow-right-end-on-rectangle"
              class="font-bold rounded-xl border-black/10 dark:border-white/10"
            >
              Login Admin
            </UButton>
          </template>
        </div>
      </div>
    </UContainer>
  </header>
</template>
