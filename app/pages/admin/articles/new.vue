<script setup lang="ts">
import { ref, computed } from 'vue'
import { useSupabaseClient, useToast, useRouter } from '#imports'
import ImageCropperModal from '~/components/ImageCropperModal.vue'

const client = useSupabaseClient()
const toast = useToast()
const router = useRouter()

const loading = ref(false)
const errorMessage = ref('')

// Form fields
const title = ref('')
const slug = ref('')
const content = ref('')
const thumbnailFile = ref<File | null>(null)
const thumbnailPreview = ref<string | null>(null)

// Modal control
const showCropper = ref(false)
const selectedFile = ref<File | null>(null)

const openFilePicker = () => {
  const input = document.createElement('input')
  input.type = 'file'
  input.accept = 'image/*'
  input.onchange = (e: Event) => {
    const files = (e.target as HTMLInputElement).files
    if (files && files[0]) {
      selectedFile.value = files[0]
      showCropper.value = true
    }
  }
  input.click()
}

// Receive cropped blob from modal
const onCropDone = (blob: Blob) => {
  const file = new File([blob], selectedFile.value?.name || 'thumbnail.png', { type: blob.type })
  thumbnailFile.value = file
  thumbnailPreview.value = URL.createObjectURL(blob)
  showCropper.value = false
}

const submitArticle = async () => {
  if (!title.value || !slug.value) {
    toast.add({ title: 'Error', description: 'Title and slug are required', color: 'red' })
    return
  }
  loading.value = true
  let thumbnailUrl = null
  if (thumbnailFile.value) {
    const filePath = `articles/${Date.now()}_${thumbnailFile.value.name}`
    const { error: uploadError } = await client.storage.from('articles').upload(filePath, thumbnailFile.value, { upsert: true })
    if (uploadError) {
      toast.add({ title: 'Error', description: uploadError.message, color: 'red' })
      loading.value = false
      return
    }
    const { data: publicData } = client.storage.from('articles').getPublicUrl(filePath)
    thumbnailUrl = publicData?.publicUrl || null
  }

  const { error: insertError } = await client.from('articles').insert([
    {
      title: title.value,
      slug: slug.value,
      content: content.value,
      thumbnail: thumbnailUrl,
    },
  ])
  loading.value = false
  if (insertError) {
    toast.add({ title: 'Error', description: insertError.message, color: 'red' })
  } else {
    toast.add({ title: 'Berhasil', description: 'Artikel dibuat', color: 'green' })
    router.push('/admin/articles')
  }
}
</script>

<template>
  <UContainer class="py-10 max-w-7xl mx-auto">
    <UProgress v-if="loading" />
    <UAlert v-if="errorMessage" title="Error" :description="errorMessage" color="red" class="mb-4" />

    <div class="mb-8">
      <h1 class="text-4xl font-black tracking-tight">Buat Artikel Baru</h1>
    </div>

    <UForm @submit.prevent="submitArticle" class="grid grid-cols-1 gap-6">
      <UFormGroup label="Judul" name="title" required>
        <UInput v-model="title" placeholder="Masukkan judul artikel" />
      </UFormGroup>

      <UFormGroup label="Slug" name="slug" required>
        <UInput v-model="slug" placeholder="slug-artikel" />
      </UFormGroup>

      <UFormGroup label="Konten" name="content">
        <UTextarea v-model="content" rows="6" placeholder="Isi konten artikel..." />
      </UFormGroup>

      <UFormGroup label="Thumbnail">
        <div class="flex items-center gap-4">
          <UButton @click="openFilePicker" color="gray" icon="i-heroicons-photo" >Pilih Gambar</UButton>
          <div v-if="thumbnailPreview" class="w-24 h-24 rounded overflow-hidden border">
            <img :src="thumbnailPreview" alt="Preview" class="object-cover w-full h-full" />
          </div>
        </div>
      </UFormGroup>

      <UButton type="submit" color="primary" :loading="loading">Simpan Artikel</UButton>
    </UForm>

    <!-- Cropper Modal -->
    <ImageCropperModal
      v-model="showCropper"
      :imageFile="selectedFile"
      :aspectRatio="16/9"
      @crop="onCropDone"
      @cancel="showCropper = false"
    />
  </UContainer>
</template>
