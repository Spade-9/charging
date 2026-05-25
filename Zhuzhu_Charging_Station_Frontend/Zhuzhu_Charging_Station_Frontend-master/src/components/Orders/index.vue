<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import type { OrderType } from '@/types/order';
import type { OrderDetailModalProps } from '@/types/orderDetailModalType'
import {
  PlusCircleOutlined,
  ReloadOutlined,
} from '@ant-design/icons-vue';
import { t } from '@/locales';
import { message } from 'ant-design-vue'
import { getOrdersApi } from '@/api/order'
import LoadingWrapper from '@/components/LoadingWrapper/index.vue'
import OrderDetailModal from '@/components/OrderDetailModal/index.vue'
import OrderCreateModal from '@/components/OrderCreateModal/index.vue'
import { formatDate } from '@/utils/formatDate'
import { displayValue } from '@/utils/display'
import { StationMode } from '@/constants/station'
import { OrderStatus } from '@/constants/order'

const orders = ref<OrderType[]>([])
const isLoading = ref(true)
const detailModalRef = ref<InstanceType<typeof OrderDetailModal> | null>(null)
const createModalRef = ref<InstanceType<typeof OrderCreateModal> | null>(null)
const keyword = ref('')
const statusFilter = ref<number | 'all'>('all')
const modeFilter = ref<number | 'all'>('all')
const timeRange = ref<'all' | '24h' | '7d' | 'month'>('all')

let queriedAt = new Date()

const fetchOrders = async () => {
  try {
    isLoading.value = true
    const result = await getOrdersApi()
    // 按 recordTime 降序排序（大的/晚的在前）
    orders.value = result.sort(
      (a: OrderType, b: OrderType) => new Date(b.recordTime).getTime() - new Date(a.recordTime).getTime(),
    )
  }
  catch (error) {
    message.error(t('message.error.getOrderError'))
    console.error('获取订单信息失败:', error)
  }
  finally {
    isLoading.value = false
    queriedAt = new Date()
  }
}

const getCurrentTime = (now: Date) => {
  const hours = String(now.getHours()).padStart(2, '0'); // 获取小时并补零
  const minutes = String(now.getMinutes()).padStart(2, '0'); // 获取分钟并补零
  const seconds = String(now.getSeconds()).padStart(2, '0'); // 获取秒并补零
  return `${hours}:${minutes}:${seconds}`; // 返回格式化的时间字符串
}

const columns = [
  { title: t('order.id'), dataIndex: 'id', key: 'id', align: 'center', width: 180, ellipsis: true, customRender: ({ text }: { text: string }) => displayValue(text) },
  { title: '用户ID', dataIndex: 'userId', key: 'userId', align: 'center', width: 120, ellipsis: true, customRender: ({ text }: { text: string }) => displayValue(text) },
  { title: t('order.recordTime'), dataIndex: 'recordTime', key: 'recordTime', align: 'center', width: 220, ellipsis: true, customRender: ({ text }: { text: string }) => displayValue(formatDate(text)) },
  { title: t('order.mode'), dataIndex: 'mode', key: 'mode', align: 'center', width: 120, ellipsis: true, customRender: ({ text }: { text: string }) => StationMode[parseInt(displayValue(text))].label },
  { title: `${t('order.chargeAmount')} (${t('unit.degree')})`, dataIndex: 'chargeAmount', key: 'chargeAmount', align: 'center', width: 160, ellipsis: true, customRender: ({ text }: { text: number }) => displayValue(text) },
  { title: `${t('order.actualCharge')} (${t('unit.degree')})`, dataIndex: 'actualCharge', key: 'actualCharge', align: 'center', width: 160, ellipsis: true, customRender: ({ text }: { text: number }) => displayValue(text) },
  { title: t('order.statusTitle'), dataIndex: 'status', key: 'status', align: 'center', width: 120, ellipsis: true, customRender: ({ text }: { text: string }) => OrderStatus[parseInt(displayValue(text))].label },
  { title: `${t('order.chargeDuration')} (${t('unit.time')})`, dataIndex: 'chargeDuration', key: 'chargeDuration', align: 'center', width: 160, ellipsis: true, customRender: ({ text }: { text: number }) => displayValue(text) },
  { title: `${t('order.chargeFee')} (${t('unit.currency')})`, dataIndex: 'chargeFee', key: 'chargeFee', align: 'center', width: 140, ellipsis: true, customRender: ({ text }: { text: number }) => displayValue(text) },
  { title: `${t('order.serviceFee')} (${t('unit.currency')})`, dataIndex: 'serviceFee', key: 'serviceFee', align: 'center', width: 140, ellipsis: true, customRender: ({ text }: { text: number }) => displayValue(text) },
  { title: `${t('order.totalFee')} (${t('unit.currency')})`, dataIndex: 'totalFee', key: 'totalFee', align: 'center', width: 140, ellipsis: true, customRender: ({ text }: { text: number }) => displayValue(text) },
]

const filteredOrders = computed(() => {
  let result = orders.value
  const key = keyword.value.trim()

  if (key) {
    result = result.filter(order =>
      String(order.id).includes(key)
      || String(order.userId).includes(key)
      || String(order.chargingStationId || '').includes(key),
    )
  }

  if (statusFilter.value !== 'all')
    result = result.filter(order => order.status === statusFilter.value)

  if (modeFilter.value !== 'all')
    result = result.filter(order => order.mode === modeFilter.value)

  if (timeRange.value !== 'all') {
    const now = new Date()
    const nowTime = now.getTime()
    let startTime = 0

    if (timeRange.value === '24h')
      startTime = nowTime - 24 * 60 * 60 * 1000
    else if (timeRange.value === '7d')
      startTime = nowTime - 7 * 24 * 60 * 60 * 1000
    else if (timeRange.value === 'month') {
      const monthStart = new Date(now.getFullYear(), now.getMonth(), 1)
      startTime = monthStart.getTime()
    }

    result = result.filter(order => {
      if (!order.recordTime)
        return false
      const time = new Date(order.recordTime).getTime()
      return time >= startTime
    })
  }

  return result
})

const resetFilters = () => {
  keyword.value = ''
  statusFilter.value = 'all'
  modeFilter.value = 'all'
  timeRange.value = 'all'
}

const handleRowClick = (record: OrderDetailModalProps) => {
  detailModalRef.value?.open({ id: record.id })
}

// 返回一个对象，事件作为对象的事件回调
const customRow = (record: OrderDetailModalProps) => {
  return {
    onClick: () => handleRowClick(record),
  }
}

const handleCreate = (payload: OrderDetailModalProps) => {
  detailModalRef.value?.open({
    mode: payload.mode,
    chargeAmount: payload.chargeAmount,
  })
}

const buttons = [
  {
    icon: PlusCircleOutlined,
    title: t('stationContainer.button.add'),
    action: () => createModalRef.value?.open(),
  },
  {
    icon: ReloadOutlined,
    title: t('stationContainer.button.reload'),
    action: () => fetchOrders(),
  },
]

onMounted(() => {
  fetchOrders();
})
</script>

<template>
  <OrderDetailModal ref="detailModalRef" @close="fetchOrders" />
  <OrderCreateModal ref="createModalRef" @create="handleCreate" />
  <LoadingWrapper :loading="isLoading" class="w-full h-full">
    <div class="flex flex-col w-full h-full items-center body-bg rounded-2xl">
      <!-- 筛选区 -->
      <div class="flex w-full items-center gap-3 px-4 py-4 border-bottom flex-wrap">
        <a-input
          v-model:value="keyword"
          allow-clear
          class="w-[260px]"
          :placeholder="t('ordersFilter.keywordPlaceholder')"
        />
        <a-select v-model:value="statusFilter" class="w-[160px]">
          <a-select-option value="all">{{ t('ordersFilter.allStatus') }}</a-select-option>
          <a-select-option
            v-for="item in OrderStatus"
            :key="item.value"
            :value="item.value"
          >
            {{ item.label }}
          </a-select-option>
        </a-select>
        <a-select v-model:value="modeFilter" class="w-[160px]">
          <a-select-option value="all">{{ t('ordersFilter.allMode') }}</a-select-option>
          <a-select-option
            v-for="item in StationMode"
            :key="item.value"
            :value="item.value"
          >
            {{ item.label }}
          </a-select-option>
        </a-select>
        <a-select v-model:value="timeRange" class="w-[160px]">
          <a-select-option value="all">{{ t('ordersFilter.allTime') }}</a-select-option>
          <a-select-option value="24h">{{ t('ordersFilter.last24h') }}</a-select-option>
          <a-select-option value="7d">{{ t('ordersFilter.last7d') }}</a-select-option>
          <a-select-option value="month">{{ t('ordersFilter.thisMonth') }}</a-select-option>
        </a-select>
        <button class="flex items-center px-4 py-2 normal-button" @click="resetFilters">
          <span class="whitespace-nowrap">{{ t('ordersFilter.reset') }}</span>
        </button>
        <div class="text-secondary ml-auto space-x-2 whitespace-nowrap text-sm">
          <span>{{ t('ordersContainer.queriedAt') }}</span>
          <span>{{ getCurrentTime(queriedAt) }}</span>
        </div>
      </div>
      <!-- 订单表格区域 -->
      <div class="flex flex-1 w-full overflow-x-auto">
        <a-table
          :columns="columns"
          :data-source="filteredOrders"
          :pagination="false"
          row-key="id"
          :scroll="{ y: 720, x: 1600 }"
          class="h-full cursor-pointer orders-table"
          :custom-row="customRow"
        />
      </div>
      <!-- 按钮 -->
      <div class="flex w-full mt-auto px-4 items-center py-4">
        <div class="flex space-x-2 items-center">
          <button
            v-for="(btn, index) in buttons"
            :key="`buuton-${index}`"
            class="flex items-center px-4 py-2 normal-button space-x-2"
            @click="btn.action"
          >
            <component :is="btn.icon" />
            <span class="whitespace-nowrap">{{ btn.title }}</span>
          </button>
        </div>
      </div>
    </div>
  </LoadingWrapper>
</template>

<style lang="scss">
@use '@/style/custom-theme' as *;
.orders-table .ant-table-thead > tr > th,
.orders-table .ant-table-tbody > tr > td {
  white-space: nowrap;
}

.orders-table .ant-table-body,
.orders-table .ant-table-content {
  overflow-x: auto !important;
}
</style>
