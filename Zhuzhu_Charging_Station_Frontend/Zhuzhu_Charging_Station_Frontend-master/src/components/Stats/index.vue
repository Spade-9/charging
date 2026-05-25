<script setup lang="ts">
import { computed, nextTick, onMounted, ref, watch } from 'vue'
import { t } from '@/locales'
import { getOrdersApi } from '@/api/order'
import type { OrderType } from '@/types/order'
import { message } from 'ant-design-vue'
import LoadingWrapper from '@/components/LoadingWrapper/index.vue'
import DigitalDisplay from '@/components/DigitalDisplay/index.vue'
import { OrderStatus } from '@/constants/order'
import { ReloadOutlined } from '@ant-design/icons-vue'

const orders = ref<OrderType[]>([])
const isLoading = ref(true)

const fetchOrders = async () => {
    try {
        isLoading.value = true
        orders.value = await getOrdersApi()
    }
    catch (error) {
        message.error(t('message.error.getOrderError'))
        console.error('获取订单信息失败:', error)
    }
    finally {
        isLoading.value = false
    }
}

const totalChargeDuration = computed(() =>
    orders.value.reduce((acc: number, order: OrderType) => acc + (order.chargeDuration || 0), 0),
)

const totalChargeCount = computed(() => orders.value.length)

const totalChargeFee = computed(() =>
    orders.value.reduce((acc: number, order: OrderType) => acc + (order.chargeFee || 0), 0),
)

const totalServiceFee = computed(() =>
    orders.value.reduce((acc: number, order: OrderType) => acc + (order.serviceFee || 0), 0),
)

const totalChargeAmount = computed(() =>
    orders.value.reduce((acc: number, order: OrderType) => acc + (order.actualCharge || 0), 0),
)

const totalFee = computed(() =>
    orders.value.reduce((acc: number, order: OrderType) => acc + (order.totalFee || 0), 0),
)

const digitalList = computed(() => [
    {
        title: t('dashboardSiderbar.digitalTitle.totalDuration'),
        number: totalChargeDuration.value,
        unit: t('unit.time'),
    },
    {
        title: t('dashboardSiderbar.digitalTitle.totalCount'),
        number: totalChargeCount.value,
        unit: t('unit.times'),
    },
    {
        title: t('dashboardSiderbar.digitalTitle.totalFee'),
        number: totalChargeFee.value,
        unit: t('unit.currency'),
    },
    {
        title: t('dashboardSiderbar.digitalTitle.totalServiceFee'),
        number: totalServiceFee.value,
        unit: t('unit.currency'),
    },
    {
        title: t('dashboardSiderbar.digitalTitle.totalAmount'),
        number: totalChargeAmount.value,
        unit: t('unit.degree'),
    },
    {
        title: t('dashboardSiderbar.digitalTitle.totalCost'),
        number: totalFee.value,
        unit: t('unit.currency'),
    },
])

const statusSummary = computed(() => OrderStatus.map(status => ({
    ...status,
    count: orders.value.filter(order => order.status === status.value).length,
})))

const last30Days = computed(() => {
    const now = new Date()
    const start = new Date(now)
    start.setDate(now.getDate() - 29)
    start.setHours(0, 0, 0, 0)

    const labelMap = new Map<string, { slow: number; fast: number }>()
    for (let i = 0; i < 30; i++) {
        const day = new Date(start)
        day.setDate(start.getDate() + i)
        const label = `${String(day.getMonth() + 1).padStart(2, '0')}-${String(day.getDate()).padStart(2, '0')}`
        labelMap.set(label, { slow: 0, fast: 0 })
    }

    orders.value.forEach(order => {
        if (!order.recordTime)
            return
        const time = new Date(order.recordTime)
        if (time.getTime() < start.getTime())
            return
        const label = `${String(time.getMonth() + 1).padStart(2, '0')}-${String(time.getDate()).padStart(2, '0')}`
        if (labelMap.has(label)) {
            const current = labelMap.get(label)
            if (!current)
                return
            if (order.mode === 1)
                current.fast += 1
            else
                current.slow += 1
            labelMap.set(label, current)
        }
    })

    return Array.from(labelMap.entries()).map(([label, value]) => ({
        label,
        slow: value.slow,
        fast: value.fast,
        total: value.slow + value.fast,
    }))
})

const hoveredBarIndex = ref<number | null>(null)
const tooltipTop = ref<number>(0)
const tooltipRef = ref<HTMLElement | null>(null)
const tooltipHeight = ref(96)

const axisLabelIndexes = computed(() => {
    const lastIndex = Math.max(0, last30Days.value.length - 1)
    return new Set([0, 7, 14, 22, lastIndex])
})

const showAxisLabel = (index: number) => axisLabelIndexes.value.has(index)

const isTooltipOnLeft = (index: number) => index >= Math.floor(last30Days.value.length / 2)

const maxDayCount = computed(() => {
    const counts = last30Days.value.map(item => item.total)
    return Math.max(1, ...counts)
})

const minDayCount = computed(() => {
    const counts = last30Days.value.map(item => item.total)
    return Math.min(0, ...counts)
})

const getSegmentHeight = (count: number) => {
    if (count <= 0)
        return '0%'
    const ratio = count / maxDayCount.value
    const percent = Math.max(4, Math.round(ratio * 100))
    return `${percent}%`
}

const getTooltipCenterTop = (pointerTop: number, barHeight: number) => {
    const tooltipHalf = tooltipHeight.value / 2
    const margin = 8
    const minCenter = tooltipHalf + margin
    const maxCenter = barHeight - tooltipHalf - margin

    if (maxCenter <= minCenter)
        return barHeight / 2

    return Math.min(Math.max(pointerTop, minCenter), maxCenter)
}

const updateTooltipPosition = async (event: MouseEvent) => {
    const target = event.currentTarget as HTMLElement | null
    if (!target)
        return

    const barRect = target.getBoundingClientRect()
    const pointerTop = event.clientY - barRect.top
    tooltipTop.value = getTooltipCenterTop(pointerTop, barRect.height)

    await nextTick()

    const tooltipRect = tooltipRef.value?.getBoundingClientRect()
    if (tooltipRect?.height)
        tooltipHeight.value = tooltipRect.height

    tooltipTop.value = getTooltipCenterTop(pointerTop, barRect.height)
}

watch(hoveredBarIndex, async (value) => {
    if (value === null)
        return

    await nextTick()
    const tooltipRect = tooltipRef.value?.getBoundingClientRect()
    if (tooltipRect?.height)
        tooltipHeight.value = tooltipRect.height
})

onMounted(() => {
    fetchOrders()
})
</script>

<template>
    <LoadingWrapper :loading="isLoading" class="w-full h-full">
        <div class="flex flex-col w-full h-full body-bg rounded-2xl p-6 gap-6">
            <div class="flex items-center justify-between">
                <div>
                    <h2 class="text-2xl font-bold text-primary">{{ t('stats.title') }}</h2>
                    <p class="text-sm text-secondary mt-1">{{ t('stats.subtitle') }}</p>
                </div>
                <button class="flex items-center px-4 py-2 normal-button space-x-2" @click="fetchOrders">
                    <ReloadOutlined />
                    <span class="whitespace-nowrap">{{ t('stationContainer.button.reload') }}</span>
                </button>
            </div>

            <div class="grid grid-cols-2 md:grid-cols-3 gap-4">
                <DigitalDisplay v-for="(item, idx) in digitalList" :key="idx" :header="item.title" :number="item.number"
                    :unit="item.unit" />
            </div>

            <div class="aesthetic-card p-4">
                <div class="text-primary text-sm font-semibold mb-3">{{ t('stats.statusTitle') }}</div>
                <div class="grid grid-cols-2 md:grid-cols-5 gap-2">
                    <div v-for="item in statusSummary" :key="item.value"
                        class="flex items-center justify-between px-3 py-2 rounded-lg border text-sm">
                        <span class="text-secondary whitespace-nowrap">{{ item.label }}</span>
                        <span class="font-bold" :style="{ color: item.color }">{{ item.count }}</span>
                    </div>
                </div>
            </div>

            <div class="aesthetic-card p-4">
                <div class="flex items-center justify-between mb-3">
                    <div class="text-primary text-sm font-semibold">{{ t('stats.recentOrdersTitle') }}</div>
                    <div class="flex items-center gap-3 text-xs text-secondary">
                        <div class="flex items-center gap-2">
                            <span class="inline-block h-2 w-2 rounded-sm bg-sky-300" />
                            <span>{{ t('stationCard.mode.slow') }}</span>
                        </div>
                        <div class="flex items-center gap-2">
                            <span class="inline-block h-2 w-2 rounded-sm bg-blue-600" />
                            <span>{{ t('stationCard.mode.fast') }}</span>
                        </div>
                    </div>
                </div>
                <div class="flex items-end gap-3 h-48 w-full overflow-visible">
                    <!-- 左侧纵轴 -->
                    <div
                        class="flex flex-col justify-between h-[calc(100%-30px)] text-[11px] text-secondary select-none pb-[6px]">
                        <span class="-translate-y-9">{{ maxDayCount }}</span>
                        <span class="-translate-y-5">{{ minDayCount }}</span>
                    </div>

                    <!-- 右侧图表 -->
                    <div class="flex flex-col h-full w-full">
                        <!-- 柱状图区 -->
                        <div class="relative flex items-end gap-1 flex-1">
                            <!-- 顶部横线 -->
                            <div class="absolute top-0 left-0 w-full h-[1px] bg-gray-300 z-0" />

                            <!-- 底部横线 -->
                            <div class="absolute bottom-0 left-0 w-full h-[1.5px] bg-gray-300 z-0" />

                            <div v-for="(item, index) in last30Days" :key="item.label"
                                class="relative flex flex-col items-center flex-1 min-w-0 h-full"
                                @mouseenter="hoveredBarIndex = index" @mousemove="updateTooltipPosition"
                                @mouseleave="hoveredBarIndex = null">
                                <!-- hover 竖直虚线 -->
                                <div v-if="hoveredBarIndex === index"
                                    class="absolute top-0 bottom-0 left-1/2 -translate-x-1/2 border border-dashed border-gray-400 pointer-events-none z-0" />

                                <!-- 柱子 -->
                                <div class="relative z-10 w-2 h-full flex flex-col-reverse overflow-visible">
                                    <template v-if="item.total > 0">
                                        <div v-if="item.slow > 0" class="w-full bg-sky-300 transition-all"
                                            :style="{ height: getSegmentHeight(item.slow) }" />
                                        <div v-if="item.fast > 0" class="w-full bg-blue-600 transition-all"
                                            :style="{ height: getSegmentHeight(item.fast) }" />
                                    </template>
                                </div>

                                <!-- tooltip -->
                                <div v-if="hoveredBarIndex === index" ref="tooltipRef"
                                    class="absolute z-20 pointer-events-none"
                                    :class="isTooltipOnLeft(index) ? 'right-3 flex-row-reverse' : 'left-3 flex-row'"
                                    :style="{ top: `${tooltipTop}px`, transform: 'translateY(-50%)' }">
                                    <div
                                        class="max-w-[220px] rounded-2xl border border-slate-200 bg-white/95 px-3 py-2 shadow-xl backdrop-blur-sm">
                                        <div class="text-xs font-semibold text-slate-800 whitespace-nowrap">
                                            {{ item.label }}
                                        </div>

                                        <div class="mt-1 space-y-1 text-xs text-slate-600">
                                            <div class="flex items-center justify-between gap-4">
                                                <span class="whitespace-nowrap">
                                                    {{ t('stats.tooltipTotal') }}
                                                </span>
                                                <span class="font-semibold text-slate-900">
                                                    {{ item.total }}
                                                </span>
                                            </div>

                                            <div class="flex items-center justify-between gap-4">
                                                <span class="whitespace-nowrap">
                                                    {{ t('stats.tooltipFast') }}
                                                </span>
                                                <span class="font-semibold text-blue-600">
                                                    {{ item.fast }}
                                                </span>
                                            </div>

                                            <div class="flex items-center justify-between gap-4">
                                                <span class="whitespace-nowrap">
                                                    {{ t('stats.tooltipSlow') }}
                                                </span>
                                                <span class="font-semibold text-sky-500">
                                                    {{ item.slow }}
                                                </span>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- 日期区域 -->
                        <div class="flex gap-1 h-[30px] items-start pt-3">
                            <div v-for="(item, index) in last30Days" :key="`${item.label}-axis`"
                                class="flex-1 text-center">
                                <div v-if="showAxisLabel(index)" class="text-[11px] text-secondary whitespace-nowrap">
                                    {{ item.label }}
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </LoadingWrapper>
</template>
