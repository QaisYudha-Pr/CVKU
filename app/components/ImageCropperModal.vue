<script setup lang="ts">
import { ref, watch, nextTick } from 'vue'
import { Cropper } from 'vue-advanced-cropper'
import 'vue-advanced-cropper/dist/style.css'

const props = defineProps<{
  modelValue: boolean
  imageFile: File | null
  aspectRatio?: number
}>()

const emit = defineEmits<{
  'update:modelValue': [boolean]
  crop: [Blob]
  cancel: []
}>()

const cropperRef = ref<InstanceType<typeof Cropper> | null>(null)
const imageUrl = ref<string>('')

// Sync internal state from prop
const isOpen = ref(props.modelValue)
watch(() => props.modelValue, (val) => { isOpen.value = val })
watch(isOpen, (val) => { emit('update:modelValue', val) })

// When modal opens AND imageFile is provided → create object URL
watch(
  () => [props.modelValue, props.imageFile] as const,
  async ([open, file]) => {
    if (open && file) {
      // revoke old url first
      if (imageUrl.value) URL.revokeObjectURL(imageUrl.value)
      imageUrl.value = URL.createObjectURL(file)
      await nextTick()
    } else if (!open) {
      if (imageUrl.value) URL.revokeObjectURL(imageUrl.value)
      imageUrl.value = ''
    }
  },
  { immediate: true }
)

function handleCrop() {
  const result = cropperRef.value?.getResult()
  const canvas = result?.canvas
  if (!canvas) return
  canvas.toBlob(
    (blob) => {
      if (blob) {
        emit('crop', blob)
        isOpen.value = false
      }
    },
    'image/jpeg',
    0.8
  )
}

function handleCancel() {
  emit('cancel')
  isOpen.value = false
}
</script>

<template>
  <UModal v-model:open="isOpen" title="Crop Gambar" class="sm:max-w-2xl">
    <template #body>
      <div class="h-96 w-full bg-gray-900 rounded-xl overflow-hidden relative border border-white/10">
        <client-only>
          <Cropper
            v-if="imageUrl"
            ref="cropperRef"
            :src="imageUrl"
            :stencil-props="{ aspectRatio: aspectRatio ?? NaN }"
            :auto-zoom="true"
            class="w-full h-full"
          />
          <div v-else class="flex items-center justify-center w-full h-full text-gray-400">
            <span>Memuat gambar...</span>
          </div>
        </client-only>
      </div>
    </template>

    <template #footer>
      <div class="flex justify-end gap-3 w-full">
        <UButton color="gray" variant="soft" @click="handleCancel">Batal</UButton>
        <UButton color="primary" icon="i-heroicons-scissors" @click="handleCrop">Crop & Simpan</UButton>
      </div>
    </template>
  </UModal>
</template>

<style scoped>
:deep(.vue-advanced-cropper) {
  width: 100% !important;
  height: 100% !important;
}
</style>
