<script setup lang="ts">
import { useRouter } from 'vue-router';
import { t } from '@/locales';

const router = useRouter();

const gotoHome = () => {
  router.push({ name: 'Dashboard' });
};
</script>

<template>
  <a-layout style="height: 100vh;" class="overflow-auto normal-bg">
    <div class="flex justify-start items-center my-4 gap-2 mx-4">
      <div class="h-10 w-10 rounded-xl bg-blue-50 flex items-center justify-center shadow-sm cursor-pointer" @click="gotoHome">
        <span class="text-2xl" aria-hidden="true">⚡</span>
      </div>
      <span class="text-2xl font-bold primary cursor-pointer" @click="gotoHome">{{ t('productName') }}</span>
    </div>
    <slot name="content" />
  </a-layout>
</template>

<style>
@use '@/style/custom-theme' as *;
</style>
