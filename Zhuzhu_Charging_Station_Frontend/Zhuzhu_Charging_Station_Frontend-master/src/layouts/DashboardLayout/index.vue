<script setup lang="ts">
import Siderbar from '@/components/Siderbar/index.vue';
import type { UserType } from '@/types/user'

const props = defineProps<{ user: UserType }>()
</script>

<template>
  <div class="flex h-full w-full normal-bg flex py-4 px-6 overflow-hidden">
    <!-- 将侧边栏背景改为 box-bg 并增加一点阴影让层级更立体 -->
    <Siderbar :user="props.user" class="w-[18%] mr-6 aesthetic-card" />
    <div class="flex flex-1 h-full aesthetic-card overflow-hidden">
      <slot />
    </div>
  </div>
</template>
