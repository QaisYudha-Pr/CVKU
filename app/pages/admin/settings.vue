<script setup lang="ts">
import { ref, watch, onBeforeUnmount } from 'vue'

definePageMeta({
  middleware: 'auth'
})

const client = useSupabaseClient()
const loading = ref(false)
const toast = useToast()

// Avatar and Logo files
const avatarFile = ref<File | null>(null)
const avatarPreview = ref('')
const logoFile = ref<File | null>(null)
const logoPreview = ref('')

// Cropper modal state
const cropperOpen = ref(false)
const cropperImageFile = ref<File | null>(null)
const cropperAspectRatio = ref<number | undefined>(undefined)
const currentCropType = ref<'avatar' | 'logo'>('avatar')

const { data: settings, refresh } = await useAsyncData('admin-settings', async () => {
  const { data } = await client.from('site_settings').select('*').eq('id', 1).single()
  return data
})

const form = ref({
  site_name: '',
  hero_title: '',
  hero_description: '',
  avatar_url: '',
  github_url: '',
  linkedin_url: '',
  twitter_url: '',
  seo_title: '',
  seo_description: '',
  site_logo: '',
  about_title: '',
  about_description: '',
  about_skills: ''
})

const handleFileSelect = (event: Event, type: 'avatar' | 'logo') => {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0] ?? null

  if (file) {
    cropperImageFile.value = file
    currentCropType.value = type
    cropperAspectRatio.value = type === 'avatar' ? 1 : undefined // 1:1 for avatar, free aspect ratio or custom for logo
    cropperOpen.value = true
  }
}

const handleCropped = (blob: Blob) => {
  const fileExt = 'jpg'
  const namePrefix = currentCropType.value === 'avatar' ? 'avatar' : 'logo'
  const newFile = new File([blob], `${namePrefix}-${Date.now()}.${fileExt}`, { type: 'image/jpeg' })

  if (currentCropType.value === 'avatar') {
    avatarFile.value = newFile
    if (avatarPreview.value) URL.revokeObjectURL(avatarPreview.value)
    avatarPreview.value = URL.createObjectURL(newFile)
  } else {
    logoFile.value = newFile
    if (logoPreview.value) URL.revokeObjectURL(logoPreview.value)
    logoPreview.value = URL.createObjectURL(newFile)
  }
}

const handleCropperCancel = () => {
  cropperImageFile.value = null
}

watch(settings, (newSettings) => {
  if (newSettings) {
    form.value = {
      site_name: newSettings.site_name || '',
      hero_title: newSettings.hero_title || '',
      hero_description: newSettings.hero_description || '',
      avatar_url: newSettings.avatar_url || '',
      github_url: newSettings.github_url || '',
      linkedin_url: newSettings.linkedin_url || '',
      twitter_url: newSettings.twitter_url || '',
      seo_title: newSettings.seo_title || '',
      seo_description: newSettings.seo_description || '',
      site_logo: newSettings.site_logo || '',
      about_title: newSettings.about_title || 'Tentang Saya',
      about_description: newSettings.about_description || '',
      about_skills: (newSettings.about_skills || []).join(', ')
    }
  }
}, { immediate: true })

import Swal from 'sweetalert2/dist/sweetalert2.js'

const handleSave = async () => {
  try {
    loading.value = true

    let avatarUrl = form.value.avatar_url
    let siteLogoUrl = form.value.site_logo
    let uploadWarning = ''

    // Upload avatar if updated
    if (avatarFile.value) {
      const fileName = `avatar-${Date.now()}.jpg`
      const filePath = `avatars/${fileName}`

      const { error: uploadError } = await client.storage
        .from('avatars')
        .upload(filePath, avatarFile.value, { upsert: true })

      if (uploadError) {
        if (uploadError.message.toLowerCase().includes('bucket')) {
          uploadWarning += 'Bucket avatars belum dibuat, avatar tidak di-upload. '
        } else {
          throw uploadError
        }
      } else {
        const { data } = client.storage.from('avatars').getPublicUrl(filePath)
        avatarUrl = data.publicUrl
      }
    }

    // Upload logo if updated
    if (logoFile.value) {
      const fileName = `logo-${Date.now()}.jpg`
      const filePath = `logos/${fileName}`

      const { error: uploadError } = await client.storage
        .from('avatars')
        .upload(filePath, logoFile.value, { upsert: true })

      if (uploadError) {
        if (uploadError.message.toLowerCase().includes('bucket')) {
          uploadWarning += 'Bucket avatars belum dibuat, logo tidak di-upload. '
        } else {
          throw uploadError
        }
      } else {
        const { data } = client.storage.from('avatars').getPublicUrl(filePath)
        siteLogoUrl = data.publicUrl
      }
    }

    const payload = {
      ...form.value,
      avatar_url: avatarUrl,
      site_logo: siteLogoUrl,
      logo_url: siteLogoUrl,
      about_skills: form.value.about_skills.split(',').map(s => s.trim()).filter(Boolean)
    }

    const { error } = await client.from('site_settings').update(payload).eq('id', 1)
    
    if (error) throw error

    form.value.avatar_url = avatarUrl
    form.value.site_logo = siteLogoUrl
    form.value.logo_url = siteLogoUrl
    
    Swal.fire({
      title: 'Berhasil Disimpan! 🎉',
      text: uploadWarning || 'Identitas, logo, dan pengaturan website telah berhasil diperbarui.',
      icon: 'success',
      confirmButtonColor: '#10b981'
    })
    
    await refresh()
    avatarFile.value = null
    logoFile.value = null

    if (avatarPreview.value) {
      URL.revokeObjectURL(avatarPreview.value)
      avatarPreview.value = ''
    }
    if (logoPreview.value) {
      URL.revokeObjectURL(logoPreview.value)
      logoPreview.value = ''
    }
  } catch (e: any) {
    Swal.fire({
      title: 'Gagal Menyimpan!',
      text: e.message,
      icon: 'error',
      confirmButtonColor: '#ef4444'
    })
  } finally {
    loading.value = false
  }
}

onBeforeUnmount(() => {
  if (avatarPreview.value) URL.revokeObjectURL(avatarPreview.value)
  if (logoPreview.value) URL.revokeObjectURL(logoPreview.value)
})
</script>

<template>
  <UContainer class="py-10 max-w-6xl">
    <div class="mb-10">
      <UButton to="/admin" variant="ghost" icon="i-heroicons-arrow-left" class="mb-4">Kembali ke Dashboard</UButton>
      <h1 class="text-5xl font-black tracking-tight">Pengaturan Situs</h1>
      <p class="text-gray-500 dark:text-gray-400 mt-3 text-lg">Kustomisasi identitas, logo, SEO, dan konten utama website Anda.</p>
    </div>

    <form @submit.prevent="handleSave" class="grid grid-cols-1 lg:grid-cols-12 gap-8">
      <!-- Sidebar Info -->
      <div class="lg:col-span-4 space-y-6">
        <UCard class="bg-primary/5 border-primary/10 overflow-hidden relative">
          <div class="absolute right-0 top-0 p-4 opacity-10">
            <UIcon name="i-heroicons-light-bulb" class="w-16 h-16" />
          </div>
          <div class="relative z-10">
            <h3 class="font-bold text-lg mb-4 flex items-center gap-2">
              <UIcon name="i-heroicons-information-circle" class="text-primary" />
              Panduan Cepat
            </h3>
            <ul class="text-sm space-y-3 text-gray-600 dark:text-gray-300">
              <li class="flex gap-2">
                <span class="text-primary font-bold">01.</span>
                <span>Upload Logo & Avatar akan mengaktifkan pemotong gambar (crop) otomatis.</span>
              </li>
              <li class="flex gap-2">
                <span class="text-primary font-bold">02.</span>
                <span>Gambar hasil crop secara otomatis dikompresi agar loading website tetap cepat.</span>
              </li>
              <li class="flex gap-2">
                <span class="text-primary font-bold">03.</span>
                <span>Sosial media URL harus diawali dengan <code>https://</code>.</span>
              </li>
            </ul>
          </div>
        </UCard>

        <UButton type="submit" block color="primary" :loading="loading" size="xl" class="shadow-lg shadow-primary/30">
          Simpan Semua Perubahan
        </UButton>
      </div>

      <!-- Main Form Area -->
      <div class="lg:col-span-8 space-y-8">
        <!-- Identitas & Logo -->
        <UCard>
          <template #header>
            <div class="flex items-center gap-2 font-bold uppercase tracking-wider text-sm text-gray-500">
              <UIcon name="i-heroicons-globe-alt" class="w-5 h-5 text-blue-500" />
              Identitas & Logo Website
            </div>
          </template>
          
          <div class="space-y-6">
            <UFormField label="Nama Website" help="Nama ini akan tampil di Navbar dan Footer">
              <UInput v-model="form.site_name" placeholder="Contoh: CVQais" class="w-full" size="lg" />
            </UFormField>

            <UFormField label="Logo Website" help="Upload file logo. Sistem akan meminta Anda melakukan cropping.">
              <div class="space-y-4">
                <input
                  type="file"
                  accept="image/*"
                  class="block w-full text-sm text-gray-500 file:mr-4 file:rounded-xl file:border-0 file:bg-primary file:px-4 file:py-2 file:text-sm file:font-semibold file:text-white hover:file:bg-primary/90"
                  @change="handleFileSelect($event, 'logo')"
                />

                <div v-if="logoPreview || form.site_logo" class="flex items-center gap-4">
                  <div class="h-20 w-20 rounded-2xl bg-gray-100 dark:bg-gray-800 flex items-center justify-center p-2 border border-black/5 dark:border-white/10 overflow-hidden">
                    <img
                      :src="logoPreview || form.site_logo"
                      alt="Logo preview"
                      class="max-h-full max-w-full object-contain"
                    />
                  </div>
                  <div class="min-w-0">
                    <p class="text-sm font-medium text-gray-700 dark:text-gray-200">Preview Logo Aktif</p>
                    <p class="text-xs text-gray-500 truncate max-w-xs">{{ logoFile?.name || form.site_logo }}</p>
                  </div>
                </div>

                <UInput v-model="form.site_logo" placeholder="Atau isi URL logo eksternal: https://..." class="w-full" icon="i-heroicons-link" />
              </div>
            </UFormField>
          </div>
        </UCard>

        <!-- SEO Settings -->
        <UCard>
          <template #header>
            <div class="flex items-center gap-2 font-bold uppercase tracking-wider text-sm text-gray-500">
              <UIcon name="i-heroicons-magnifying-glass" class="w-5 h-5 text-green-500" />
              Pengaturan SEO (Search Engine Optimization)
            </div>
          </template>
          
          <div class="space-y-6">
            <UFormField label="Judul SEO (SEO Title)" help="Judul yang muncul di tab browser dan hasil pencarian Google">
              <UInput v-model="form.seo_title" placeholder="Contoh: Qais Yudha - Portfolio Web Developer" class="w-full" size="lg" />
            </UFormField>
            
            <UFormField label="Deskripsi SEO (SEO Description)" help="Deskripsi ringkas situs yang muncul di mesin pencari">
              <UTextarea v-model="form.seo_description" :rows="3" placeholder="Contoh: Portfolio profesional Qais Yudha sebagai Frontend Engineer dengan spesialisasi Vue/Nuxt..." class="w-full text-base" />
            </UFormField>
          </div>
        </UCard>

        <!-- Hero Section -->
        <UCard>
          <template #header>
            <div class="flex items-center gap-2 font-bold uppercase tracking-wider text-sm text-gray-500">
              <UIcon name="i-heroicons-sparkles" class="w-5 h-5 text-yellow-500" />
              Konten Banner (Hero)
            </div>
          </template>
          
          <div class="space-y-6">
            <UFormField label="Judul Utama (Hero Title)">
              <UInput v-model="form.hero_title" placeholder="Halo, Saya Qais Yudha" class="w-full" size="lg" />
            </UFormField>
            
            <UFormField label="Deskripsi Hero">
              <UTextarea v-model="form.hero_description" :rows="4" placeholder="Ceritakan singkat siapa Anda..." class="w-full text-base" />
            </UFormField>

            <UFormField label="Foto Profil (Avatar)" help="Pilih file lokal untuk dipotong (crop) atau isi URL gambar publik">
              <div class="space-y-4">
                <input
                  type="file"
                  accept="image/*"
                  class="block w-full text-sm text-gray-500 file:mr-4 file:rounded-xl file:border-0 file:bg-primary file:px-4 file:py-2 file:text-sm file:font-semibold file:text-white hover:file:bg-primary/90"
                  @change="handleFileSelect($event, 'avatar')"
                />

                <div v-if="avatarPreview || form.avatar_url" class="flex items-center gap-4">
                  <img
                    :src="avatarPreview || form.avatar_url"
                    alt="Avatar preview"
                    class="h-20 w-20 rounded-2xl object-cover border border-white/10"
                  />
                  <div class="min-w-0">
                    <p class="text-sm font-medium text-gray-700 dark:text-gray-200">Preview avatar aktif</p>
                    <p class="text-xs text-gray-500 truncate max-w-xs">{{ avatarFile?.name || form.avatar_url }}</p>
                  </div>
                </div>

                <UInput v-model="form.avatar_url" placeholder="https://..." class="w-full" icon="i-heroicons-link" />
              </div>
            </UFormField>
          </div>
        </UCard>

        <!-- About Section Settings -->
        <UCard>
          <template #header>
            <div class="flex items-center gap-2 font-bold uppercase tracking-wider text-sm text-gray-500">
              <UIcon name="i-heroicons-user-circle" class="w-5 h-5 text-indigo-500" />
              Konten Halaman About
            </div>
          </template>
          
          <div class="space-y-6">
            <UFormField label="Judul Halaman About (Header)">
              <UInput v-model="form.about_title" placeholder="Contoh: Tentang Saya" class="w-full" size="lg" />
            </UFormField>
            
            <UFormField label="Deskripsi / Biografi About">
              <UTextarea v-model="form.about_description" :rows="4" placeholder="Ceritakan latar belakang & pengalaman Anda..." class="w-full text-base" />
            </UFormField>

            <UFormField label="Daftar Keahlian (Skills)" help="Pisahkan dengan koma">
              <UInput v-model="form.about_skills" placeholder="Nuxt 3, Vue.js, TypeScript, Tailwind CSS, Supabase" icon="i-heroicons-wrench-screwdriver" class="w-full" />
            </UFormField>
          </div>
        </UCard>

        <!-- Social Media -->
        <UCard>
          <template #header>
            <div class="flex items-center gap-2 font-bold uppercase tracking-wider text-sm text-gray-500">
              <UIcon name="i-heroicons-share" class="w-5 h-5 text-purple-500" />
              Koneksi Sosial
            </div>
          </template>
          
          <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
            <UFormField label="GitHub URL">
              <UInput v-model="form.github_url" icon="i-simple-icons-github" placeholder="https://github.com/..." class="w-full" />
            </UFormField>
            
            <UFormField label="LinkedIn URL">
              <UInput v-model="form.linkedin_url" icon="i-simple-icons-linkedin" placeholder="https://linkedin.com/..." class="w-full" />
            </UFormField>

            <UFormField label="Twitter/X URL" class="md:col-span-2">
              <UInput v-model="form.twitter_url" icon="i-simple-icons-twitter" placeholder="https://twitter.com/..." class="w-full" />
            </UFormField>
          </div>
        </UCard>
      </div>
    </form>

    <!-- Cropper Modal Component -->
    <ImageCropperModal
      v-model="cropperOpen"
      :image-file="cropperImageFile"
      :aspect-ratio="cropperAspectRatio"
      @crop="handleCropped"
      @cancel="handleCropperCancel"
    />
  </UContainer>
</template>

