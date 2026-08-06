<script setup lang="ts">
import { computed } from 'vue'

const route = useRoute()
const client = useSupabaseClient()

const showBreadcrumb = computed(() => route.path !== '/')

const { data: settings } = await useAsyncData('site-settings-seo', async () => {
  try {
    const { data } = await client.from('site_settings').select('seo_title, seo_description').eq('id', 1).single()
    return data
  } catch (error) {
    console.error('Failed to load SEO settings:', error)
    return null
  }
})

useSeoMeta({
  title: () => settings.value?.seo_title || 'CVQais - Portfolio',
  ogTitle: () => settings.value?.seo_title || 'CVQais - Portfolio',
  description: () => settings.value?.seo_description || 'Portfolio of Qais Yudha',
  ogDescription: () => settings.value?.seo_description || 'Portfolio of Qais Yudha'
})
</script>

<template>
  <UApp class="min-h-screen bg-white text-gray-900 dark:bg-[#07090e] dark:text-gray-100 transition-colors duration-300">
    <NuxtRouteAnnouncer />
    <Navbar />
    <Breadcrumb v-if="showBreadcrumb" />
    <NuxtPage />
    <Footer />
  </UApp>
</template>