<script setup lang="ts">
import { computed } from 'vue'
import { t } from '@/locales';
import { logoutApi } from '@/api/login';
import type { UserType } from '@/types/user';
import { message } from 'ant-design-vue'
import {
  AppstoreOutlined,
  BarChartOutlined,
  InfoCircleOutlined,
  LogoutOutlined,
  UnorderedListOutlined,
} from '@ant-design/icons-vue';
import { useRouter } from 'vue-router';
import { useAppStore } from '@/store/app';

const props = defineProps<{ user: UserType }>()
const router = useRouter();
const isAdmin = props.user.roles.includes('ROLE_ADMIN')
const appStore = useAppStore()

const buttons = [
  {
    icon: AppstoreOutlined,
    title: t('dashboardSiderbar.button.chargePanel'),
    action: () => router.push({ name: 'Home' }),
  },
  {
    icon: BarChartOutlined,
    title: t('dashboardSiderbar.button.stats'),
    action: () => router.push({ name: 'StatsPage' }),
  },
  {
    icon: UnorderedListOutlined,
    title: t('dashboardSiderbar.button.allOrders'),
    action: () => router.push({ name: 'OrdersPage' }),
  },
  isAdmin
    ? {
        icon: InfoCircleOutlined,
        title: t('dashboardSiderbar.button.adminPanel'),
        action: () => router.push({ name: 'ManagePage' }),
      }
    : null,
].filter(Boolean); // 过滤掉 null

const userInitial = computed(() => {
  const name = props.user.username?.trim()
  return name ? name[0].toUpperCase() : '?'
})

const toggleTheme = () => {
  appStore.setDarkMode(!appStore.isDarkMode)
}

const handlelogout = async () => {
  await logoutApi()
  message.success(t('message.success.logout'))
}
</script>

<template>
  <div class="flex flex-col h-full py-4">
    <!-- 头部 -->
    <div class="flex items-center gap-3 cursor-pointer justify-center mb-6 py-2">
      <div class="h-10 w-10 rounded-xl bg-blue-50 flex items-center justify-center shadow-sm">
        <span class="text-2xl" aria-hidden="true">⚡</span>
      </div>
      <span class="text-2xl font-bold ml-2 primary">{{ t('productName') }}</span>
    </div>

    <!-- 按钮 -->
    <div class="flex flex-col w-full px-6 space-y-3">
      <button
        v-for="(btn, index) in buttons"
        :key="`buuton-${index}`"
        class="flex-1 flex items-center justify-start px-4 py-3 rounded-xl aesthetic-card hover:shadow-md transition-all space-x-3 text-primary"
        @click="btn?.action"
      >
        <component :is="btn?.icon" class="text-xl primary" />
        <span class="text-base font-medium whitespace-nowrap">{{ btn?.title }}</span>
      </button>
    </div>

    <div class="flex-1" />

    <!-- 用户信息 -->
    <div class="flex w-full px-6 pb-2">
      <div class="flex gap-3 w-full items-center justify-between">
        <div class="flex items-center gap-3">
          <div class="h-10 w-10 cursor-pointer shadow-sm rounded-full border border-gray-100 bg-blue-100 text-blue-700 flex items-center justify-center text-sm font-bold">
            {{ userInitial }}
          </div>
          <span class="text-lg font-bold text-primary truncate max-w-[80px]">{{ props.user.username }}</span>
        </div>
        <div class="flex gap-3 items-center">
          <svg width="24" height="24" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg" class="theme-toggle cursor-pointer hover:opacity-70 transition-opacity" @click="toggleTheme">
            <g clip-path="url(#clip0_86_308)">
              <path d="M8.00033 0.666748V2.00008M8.00033 14.0001V15.3334M2.81366 2.81341L3.76033 3.76008M12.2403 12.2401L13.187 13.1867M0.666992 8.00008H2.00033M14.0003 8.00008H15.3337M2.81366 13.1867L3.76033 12.2401M12.2403 3.76008L13.187 2.81341M11.3337 8.00008C11.3337 9.84103 9.84127 11.3334 8.00033 11.3334C6.15938 11.3334 4.66699 9.84103 4.66699 8.00008C4.66699 6.15913 6.15938 4.66675 8.00033 4.66675C9.84127 4.66675 11.3337 6.15913 11.3337 8.00008Z" stroke="var(--normal-layout-text-secondary-color)" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" />
            </g>
            <defs>
              <clipPath id="clip0_86_308">
                <rect width="16" height="16" fill="white" />
              </clipPath>
            </defs>
          </svg>
          <div class="flex items-center justify-center cursor-pointer hover:opacity-70 transition-opacity" @click="handlelogout">
            <LogoutOutlined class="text-xl text-red-500" />
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<style lang="scss">
@use '@/style/custom-theme' as *;
.theme-toggle {
  cursor: pointer;
  transition: transform 0.3s ease;

  &:hover {
    transform: scale(1.1);
  }
}
</style>
