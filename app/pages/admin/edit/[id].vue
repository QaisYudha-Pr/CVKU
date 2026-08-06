<script setup lang="ts">
import { ref, watch, onBeforeUnmount } from 'vue'

definePageMeta({
  middleware: 'auth'
})

const route = useRoute()
const router = useRouter()
const client = useSupabaseClient()
const loading = ref(false)
const projectId = parseInt(route.params.id as string)

const { data: project } = await useAsyncData('project-' + projectId, async () => {
  const { data } = await client.from('projects').select('*').eq('id', projectId).single()
  return data
})

const form = ref({
  title: '',
  slug: '',
  description: '',
  content: '',
  image: '',
  tags: '',
  link: '',
  is_featured: false
})

// Preset Kategori & Teknologi
const presetTechs = [
  'Nuxt 3', 'Vue.js', 'React', 'Tailwind CSS', 'Supabase', 
  'TypeScript', 'Node.js', 'Web App', 'UI/UX Design', 'Fullstack'
]

const toggleTech = (tech: string) => {
  const currentTags = form.value.tags
    ? form.value.tags.split(',').map(t => t.trim()).filter(Boolean)
    : []
  
  if (currentTags.includes(tech)) {
    const updated = currentTags.filter(t => t !== tech)
    form.value.tags = updated.join(', ')
  } else {
    currentTags.push(tech)
    form.value.tags = currentTags.join(', ')
  }
}

const isTechSelected = (tech: string) => {
  if (!form.value.tags) return false
  const currentTags = form.value.tags.split(',').map(t => t.trim())
  return currentTags.includes(tech)
}

// Image cropper state
const projectImageFile = ref<File | null>(null)
const projectImagePreview = ref('')
const cropperOpen = ref(false)
const cropperImageFile = ref<File | null>(null)

// Full Image Preview Modal state
const fullImageModalOpen = ref(false)

const handleFileSelect = (event: Event) => {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0] ?? null
  if (file) {
    cropperImageFile.value = file
    cropperOpen.value = true
  }
}

const handleCropped = (blob: Blob) => {
  const newFile = new File([blob], `project-${Date.now()}.jpg`, { type: 'image/jpeg' })
  projectImageFile.value = newFile
  
  if (projectImagePreview.value) {
    URL.revokeObjectURL(projectImagePreview.value)
  }
  projectImagePreview.value = URL.createObjectURL(newFile)
}

const handleCropperCancel = () => {
  cropperImageFile.value = null
}

const populateForm = (p: any) => {
  if (!p) return
  form.value = {
    title: p.title || '',
    slug: p.slug || '',
    description: p.description || '',
    content: p.content || '',
    image: p.image || '',
    tags: Array.isArray(p.tags) ? p.tags.join(', ') : (p.tags || ''),
    link: p.link || '',
    is_featured: p.is_featured || false
  }
}

// Populate form on initial load
watch(project, (newProject) => {
  if (newProject) {
    populateForm(newProject)
  }
}, { immediate: true })

const handleSubmit = async () => {
  try {
    loading.value = true

    let imageUrl = form.value.image

    // Upload cropped project image to storage if updated
    if (projectImageFile.value) {
      const fileName = `project-${Date.now()}.jpg`
      const filePath = `projects/${fileName}`

      const { error: uploadError } = await client.storage
        .from('projects')
        .upload(filePath, projectImageFile.value, { upsert: true })

      if (uploadError) {
        if (uploadError.message.toLowerCase().includes('bucket')) {
          throw new Error('Bucket "projects" belum dibuat di Supabase Storage. Buat bucket bernama "projects" terlebih dahulu.')
        }
        throw uploadError
      }

      const { data } = client.storage.from('projects').getPublicUrl(filePath)
      imageUrl = data.publicUrl
    }

    const { error } = await client.from('projects').update({
      ...form.value,
      image: imageUrl,
      tags: form.value.tags.split(',').map(t => t.trim()).filter(t => t)
    }).eq('id', projectId)
    
    if (error) throw error
    router.push('/admin')
  } catch (e: any) {
    alert(e.message)
  } finally {
    loading.value = false
  }
}

// Auto-generate slug from title ONLY if slug is empty
watch(() => form.value.title, (newTitle) => {
  if (!form.value.slug && newTitle) {
    form.value.slug = newTitle.toLowerCase().replace(/ /g, '-').replace(/[^\w-]+/g, '')
  }
})

onBeforeUnmount(() => {
  if (projectImagePreview.value) {
    URL.revokeObjectURL(projectImagePreview.value)
  }
})
</script>

<template>
  <UContainer class="py-10 max-w-6xl">
    <div class="mb-10">
      <UButton to="/admin" variant="ghost" icon="i-heroicons-arrow-left" class="mb-4">Kembali ke Dashboard</UButton>
      <div class="flex flex-col md:flex-row md:items-end justify-between gap-6">
        <div>
          <h1 class="text-4xl font-black tracking-tight flex items-center gap-3">
            <UIcon name="i-heroicons-pencil-square" class="text-primary w-10 h-10" />
            Edit: {{ project?.title || 'Loading...' }}
          </h1>
          <p class="text-gray-500 mt-2 text-lg">Sesuaikan detail project agar tetap relevan dengan update terbaru.</p>
        </div>
        <div class="flex gap-4">
          <UButton @click="handleSubmit" color="primary" :loading="loading" size="xl" icon="i-heroicons-check-circle" class="px-10 shadow-lg shadow-primary/20">
            Simpan Perubahan
          </UButton>
        </div>
      </div>
    </div>

    <form @submit.prevent="handleSubmit" class="grid grid-cols-1 lg:grid-cols-12 gap-8">
      <!-- Main Content -->
      <div class="lg:col-span-8 space-y-6">
        <UCard shadow="md">
          <template #header>
            <div class="flex items-center gap-2 font-bold uppercase tracking-wider text-xs text-gray-500">
              <UIcon name="i-heroicons-document-text" class="w-4 h-4 text-primary" />
              Konten & Deskripsi Utama
            </div>
          </template>
          
          <div class="space-y-6">
            <UFormField label="Judul Project" required>
              <UInput v-model="form.title" placeholder="Contoh: E-Commerce Platform Modern" class="w-full" size="xl" />
            </UFormField>

            <UFormField label="Slug URL (Otomatis)" required help="Ganti slug dengan hati-hati jika project sudah dipublikasikan">
              <UInput v-model="form.slug" placeholder="e-commerce-platform-modern" class="w-full font-mono text-sm bg-gray-50 dark:bg-white/5" />
            </UFormField>

            <UFormField label="Deskripsi Singkat">
              <UInput v-model="form.description" placeholder="Penjelasan singkat project dalam 1-2 kalimat" class="w-full" size="lg" />
            </UFormField>

            <UFormField label="Konten Detail (Markdown)">
              <UTextarea v-model="form.content" :rows="16" placeholder="# Detail Project..." class="w-full font-mono text-base" />
            </UFormField>
          </div>
        </UCard>
      </div>

      <!-- Sidebar -->
      <div class="lg:col-span-4 space-y-6">
        <!-- Media & Highlight Gambar -->
        <UCard>
          <template #header>
            <div class="flex items-center justify-between">
              <div class="flex items-center gap-2 font-bold uppercase tracking-wider text-xs text-gray-500">
                <UIcon name="i-heroicons-photo" class="w-4 h-4 text-purple-500" />
                Highlight & Preview Gambar
              </div>
            </div>
          </template>
          
          <div class="space-y-5">
            <UFormField label="Upload & Crop Gambar" help="Pilih file lokal untuk dipotong rasio 16:9">
              <div class="space-y-4">
                <input
                  type="file"
                  accept="image/*"
                  class="block w-full text-sm text-gray-500 file:mr-4 file:rounded-xl file:border-0 file:bg-primary file:px-4 file:py-2 file:text-sm file:font-semibold file:text-white hover:file:bg-primary/90"
                  @change="handleFileSelect"
                />

                <!-- Image Preview Box -->
                <div v-if="projectImagePreview || form.image" class="relative group aspect-video rounded-xl overflow-hidden border border-black/10 dark:border-white/10 bg-gray-900">
                  <img :src="projectImagePreview || form.image" class="w-full h-full object-cover transition-transform group-hover:scale-105" />
                  <div class="absolute inset-0 bg-black/60 opacity-0 group-hover:opacity-100 transition-opacity flex items-center justify-center gap-2">
                    <UButton size="xs" color="gray" icon="i-heroicons-arrows-pointing-out" @click="fullImageModalOpen = true">
                      Full Preview
                    </UButton>
                  </div>
                </div>
                
                <UInput v-model="form.image" placeholder="Atau tempel URL gambar eksternal: https://..." icon="i-heroicons-link" class="w-full" />
              </div>
            </UFormField>

            <UFormField label="Live Demo URL">
              <UInput v-model="form.link" placeholder="https://demo-project.com" icon="i-heroicons-arrow-top-right-on-square" class="w-full" />
            </UFormField>

            <div class="pt-2 border-t border-gray-200 dark:border-white/10 flex items-center justify-between">
              <div>
                <p class="text-sm font-semibold">Tampilkan di Selected Works</p>
                <p class="text-xs text-gray-500">Sematkan bintang di halaman utama</p>
              </div>
              <USwitch v-model="form.is_featured" color="primary" />
            </div>
          </div>
        </UCard>

        <!-- Kategori & Teknologi (Tag Selector) -->
        <UCard>
          <template #header>
            <div class="flex items-center gap-2 font-bold uppercase tracking-wider text-xs text-gray-500">
              <UIcon name="i-heroicons-tag" class="w-4 h-4 text-emerald-500" />
              Kategori & Teknologi
            </div>
          </template>

          <div class="space-y-4">
            <UFormField label="Input Manual / Edit" help="Pisahkan dengan koma">
              <UInput v-model="form.tags" placeholder="Nuxt 3, Vue.js, Tailwind CSS" icon="i-heroicons-wrench-screwdriver" class="w-full" />
            </UFormField>

            <div>
              <p class="text-xs font-semibold text-gray-500 mb-2">Pilih Cepat (Preset Badges):</p>
              <div class="flex flex-wrap gap-1.5">
                <UBadge
                  v-for="tech in presetTechs"
                  :key="tech"
                  :color="isTechSelected(tech) ? 'primary' : 'gray'"
                  :variant="isTechSelected(tech) ? 'solid' : 'soft'"
                  class="cursor-pointer transition-all hover:scale-105 select-none"
                  @click="toggleTech(tech)"
                >
                  <UIcon :name="isTechSelected(tech) ? 'i-heroicons-check' : 'i-heroicons-plus'" class="w-3 h-3 mr-1" />
                  {{ tech }}
                </UBadge>
              </div>
            </div>
          </div>
        </UCard>

        <UButton to="/admin" block variant="ghost" color="gray" size="lg">
          Batalkan & Keluar
        </UButton>
      </div>
    </form>

    <!-- Cropper Modal Component -->
    <ImageCropperModal
      v-model="cropperOpen"
      :image-file="cropperImageFile"
      :aspect-ratio="16 / 9"
      @crop="handleCropped"
      @cancel="handleCropperCancel"
    />

    <!-- Full Image Preview Modal -->
    <UModal v-model:open="fullImageModalOpen" title="Preview Gambar Full" class="sm:max-w-4xl">
      <template #body>
        <div class="flex items-center justify-center p-2 bg-black/90 rounded-xl overflow-hidden">
          <img :src="projectImagePreview || form.image" alt="Full Preview" class="max-h-[75vh] w-auto object-contain rounded-lg shadow-2xl" />
        </div>
      </template>
    </UModal>
  </UContainer>
</template>
