<template>
  <div class="gx-page base-page">
    <SectNav active="base" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>据点</h1>
        <p>后勤控制台 —— 采购物资、布置防线、短暂休息</p>
      </div>
      <div class="gx-hero-actions">
        <span class="coin-pill">诡币 <b>{{ data.coins ?? 0 }}</b></span>
      </div>
    </header>

    <div class="resource-notice">
      <b>资源管制</b>
      <span>物资总量有限，委托奖励产出缓慢。强效药剂与意识锚点属于高危权限物资，请按任务风险配给。</span>
    </div>

    <!-- 据点概览 -->
    <section class="base-overview">
      <div class="overview-item">
        <span>可用诡币</span><b>{{ data.coins ?? 0 }}</b><small>委托与收容结算</small>
      </div>
      <div class="overview-item">
        <span>当前侵蚀</span><b :class="erosionTone">{{ status.erosion ?? 0 }}<i>%</i></b><small>{{ status.bodyState || '状态同步中' }}</small>
      </div>
      <div class="overview-item">
        <span>意识锚点</span><b>{{ status.anchors ?? 0 }}</b><small>唯一回溯保命物资</small>
      </div>
      <div class="overview-item">
        <span>据点污染</span><b :class="pollutionClass">{{ data.pollutionRisk || 0 }}<i>%</i></b><small>{{ riskLabel }}风险</small>
      </div>
      <div class="overview-item">
        <span>库存物资</span><b>{{ inventoryCount }}</b><small>{{ inventoryKinds }} 类物品</small>
      </div>
    </section>

    <div class="gx-cols">
      <!-- 左列：物资商店 + 仓库 -->
      <div>
        <section class="gx-panel">
          <div class="gx-panel-title">物资商店 <span class="gx-sub">按任务风险配给，高危物资需权限</span></div>
          <div class="gx-chips shop-filters">
            <button v-for="cat in supplyCategories" :key="cat" type="button" class="gx-chip" :class="{ active: activeSupplyCat === cat }" @click="activeSupplyCat = cat">{{ cat }}</button>
          </div>
          <p v-if="!filteredSupplies.length" class="gx-empty">当前分类暂无物资</p>
          <div v-else class="shop-list">
            <div v-for="s in filteredSupplies" :key="s.id" class="shop-item">
              <span class="line-icon" aria-hidden="true"></span>
              <div class="shop-info">
                <div class="shop-title-line">
                  <h4>{{ s.name }}</h4>
                  <span class="supply-class" :class="{ restricted: isRestricted(s) }">{{ isRestricted(s) ? '权限物资' : '常规补给' }}</span>
                </div>
                <p>{{ s.effect }}</p>
                <small class="stock-line">库存：{{ s.stock == null ? '统一配给' : s.stock }}</small>
              </div>
              <div class="shop-buy">
                <div class="price-stack"><span class="shop-price">{{ s.price }}</span><small>合计 {{ (s.price || 0) * (qtyMap[s.id] || 1) }}</small></div>
                <input v-model.number="qtyMap[s.id]" type="number" min="1" max="99" class="qty-input" :disabled="busy">
                <button type="button" class="gx-btn gx-btn-sm gx-btn-primary" :disabled="busy || !canBuy(s)" @click="buy(s)">购入</button>
              </div>
            </div>
          </div>
          <div v-if="supplyAdvice.length" class="supply-advice">
            <span>补给建议</span>
            <p>{{ supplyAdvice.join('；') }}</p>
          </div>
        </section>

        <section class="gx-panel">
          <div class="gx-panel-title">仓库清单 <span class="gx-sub">共 {{ inventoryCount }} 件</span></div>
          <div class="gx-chips shop-filters">
            <button v-for="cat in inventoryCategories" :key="cat" type="button" class="gx-chip" :class="{ active: activeInventoryCat === cat }" @click="activeInventoryCat = cat">{{ cat }}</button>
          </div>
          <p v-if="!data.inventory?.length" class="gx-empty">仓库空空如也，去商店采购吧</p>
          <p v-else-if="!filteredInventory.length" class="gx-empty">当前分类暂无库存</p>
          <table v-else class="inv-table">
            <thead><tr><th>物资</th><th>类别</th><th class="num">数量</th><th class="num">操作</th></tr></thead>
            <tbody>
              <tr v-for="inv in filteredInventory" :key="inv.id">
                <td>
                  <div class="inv-name">{{ inv.name }}</div>
                  <small v-if="inv.quantity <= 1" class="low-stock">库存偏低</small>
                </td>
                <td class="cat">{{ inv.category }}</td>
                <td class="num">×{{ inv.quantity }}</td>
                <td class="num">
                  <button
                    v-if="isUsable(inv)"
                    type="button" class="gx-btn gx-btn-sm"
                    :disabled="busy || inv.quantity <= 0" @click="use(inv)"
                  >{{ inv.category === '压制药剂' ? '服用' : '装配' }}</button>
                  <span v-else class="dash">{{ invUseHint(inv) }}</span>
                </td>
              </tr>
            </tbody>
          </table>
        </section>
      </div>

      <!-- 右列：出发检查 + 据点布置 + 休息 -->
      <div>
        <section class="gx-panel readiness-panel" :class="{ 'ready': readiness.percent === 100, 'danger': readiness.percent < 60 }">
          <div class="gx-panel-title">出发前检查 <span class="gx-sub">准备度 {{ readiness.percent }}%</span></div>
          <div class="readiness-bar"><div :style="{ width: readiness.percent + '%' }"></div></div>
          <ul class="check-list">
            <li v-for="item in readiness.items" :key="item.label" :class="{ ok: item.ok }">
              <span class="check-mark">{{ item.ok ? '✓' : '!' }}</span>
              <div><b>{{ item.label }}</b><small>{{ item.hint }}</small></div>
            </li>
          </ul>
          <button type="button" class="gx-btn gx-btn-primary mission-entry" @click="goMission">前往委托终端</button>
        </section>

        <section class="gx-panel">
          <div class="gx-panel-title">据点布置 <span class="gx-sub">已启用 {{ installedCount }} / {{ data.facilities.length }}</span></div>
          <!-- 简易平面图 -->
          <div class="floorplan">
            <div class="fp-grid">
              <div v-for="(f, i) in data.facilities" :key="f.id" class="fp-cell" :class="{ 'node-on': f.installed === 1, 'node-hot': isHot(f) }">
                <span class="fp-node"></span>
                <span class="fp-label">{{ f.name }}</span>
              </div>
              <div class="fp-cell fp-self"><span class="fp-self-mark"></span><span class="fp-label">据点</span></div>
            </div>
            <div class="fp-legend"><span><i class="lg cool"></i>已启用</span><span><i class="lg off"></i>未启用</span><span><i class="lg hot"></i>污染偏高</span></div>
          </div>

          <div class="pollution-head">
            <span>据点污染风险</span>
            <b :class="pollutionClass">{{ riskLabel }} · {{ data.pollutionRisk || 0 }}%</b>
          </div>
          <div class="pollution-bar"><div class="pollution-fill" :style="{ width: (data.pollutionRisk || 0) + '%' }"></div></div>

          <ul class="facility-list">
            <li v-for="f in data.facilities" :key="f.id" class="facility-row">
              <div class="facility-info">
                <strong>{{ f.name }}</strong>
                <span>污染 -{{ f.reduceValue }}% · {{ f.effect }}</span>
              </div>
              <button type="button" class="gx-btn gx-btn-sm" :class="{ 'gx-btn-primary': f.installed === 1 }" :disabled="busy" @click="toggleFacility(f)">
                {{ f.installed === 1 ? '已安装' : '安装' }}
              </button>
            </li>
          </ul>
        </section>

        <section class="gx-panel rest-panel" :class="{ 'rest-blocked': restState.reason === '侵蚀过高，休息无效' }">
          <div class="gx-panel-title">据点休息 <span class="gx-sub">当前侵蚀 {{ status.erosion ?? 0 }}%</span></div>
          <p class="rest-desc">每次休息压制 6% 侵蚀，两次有效休息至少间隔 10 分钟。侵蚀达到 70% 时休息无效，必须先使用压制药剂；休整不能根除鬼化倾向。</p>
          <div class="rest-rules">
            <span>冷却 <b>10 分钟</b></span><span>休息阈值 <b>侵蚀 &lt; 70%</b></span><span>保命回溯 <b>意识锚点</b></span>
          </div>
          <div class="rest-effect"><span>预期效果</span><b>侵蚀 -6%</b><small>最低保留 3%</small></div>
          <p class="rest-status" :class="{ warning: !restState.available }">
            {{ restState.reason }}<template v-if="restCooldownSeconds > 0"> · 剩余 {{ restCountdown }}</template>
          </p>
          <button type="button" class="rest-btn" :disabled="busy || !restState.available" @click="doRest">
            {{ restState.reason === '侵蚀过高，休息无效' ? '侵蚀过高 · 休息无效' : restCooldownSeconds > 0 ? `休息冷却中 · ${restCountdown}` : restState.reason === '侵蚀处于极低水平' ? '侵蚀处于极低水平' : '执行据点休整' }}
          </button>
        </section>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, onUnmounted, reactive, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import { gxBase, gxBuySupply, gxToggleFacility, gxRest, gxUseSupply, gxStatus } from '../api/gx'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()

const data = ref({ supplies: [], inventory: [], facilities: [], pollutionRisk: 0, coins: 0 })
const status = ref({ erosion: 0, bodyState: '同步中', anchors: 0 })
const qtyMap = reactive({})
const busy = ref(false)
const activeSupplyCat = ref('全部')
const activeInventoryCat = ref('全部')
const restCooldownSeconds = ref(0)
let restTimer = null
const supplyCategories = ['全部', '压制药剂', '意识锚点耗材', '封印胶带', '信号屏蔽器', '驭鬼辅助']
const inventoryCategories = ['全部', '可消耗', '任务物资']

const filteredSupplies = computed(() => activeSupplyCat.value === '全部'
  ? data.value.supplies || []
  : (data.value.supplies || []).filter(s => s.category === activeSupplyCat.value))
const filteredInventory = computed(() => {
  const list = data.value.inventory || []
  if (activeInventoryCat.value === '可消耗') return list.filter(isUsable)
  if (activeInventoryCat.value === '任务物资') return list.filter(i => !isUsable(i))
  return list
})
const inventoryCount = computed(() => (data.value.inventory || []).reduce((sum, i) => sum + (i.quantity || 0), 0))
const inventoryKinds = computed(() => (data.value.inventory || []).filter(i => (i.quantity || 0) > 0).length)
const installedCount = computed(() => (data.value.facilities || []).filter(f => f.installed === 1).length)
const erosionTone = computed(() => (status.value.erosion || 0) >= 70 ? 'erosion-high' : (status.value.erosion || 0) >= 45 ? 'erosion-mid' : 'erosion-low')
const restState = computed(() => {
  const state = data.value.rest || {}
  if (restCooldownSeconds.value > 0 && (status.value.erosion || 0) < (state.erosionLimit ?? 70) && (status.value.erosion || 0) > 3) {
    return { ...state, available: false, reason: '休息冷却中' }
  }
  if (state.reason === '休息冷却中' && restCooldownSeconds.value === 0) {
    return { ...state, available: true, reason: '可休息' }
  }
  return state
})
const restCountdown = computed(() => {
  const seconds = restCooldownSeconds.value
  return `${String(Math.floor(seconds / 60)).padStart(2, '0')}:${String(seconds % 60).padStart(2, '0')}`
})
const readiness = computed(() => {
  const inv = data.value.inventory || []
  const countOf = cat => inv.filter(i => i.category === cat).reduce((sum, i) => sum + (i.quantity || 0), 0)
  const items = [
    { label: '侵蚀处于可控范围', ok: (status.value.erosion || 0) < 70, hint: '侵蚀达到 70% 后进入高危区间' },
    { label: '携带压制药剂', ok: countOf('压制药剂') > 0, hint: '至少 1 份，用于短暂压制侵蚀' },
    { label: '保留意识锚点', ok: (status.value.anchors || 0) > 0, hint: '唯一的回溯保命手段' },
    { label: '配备任务物资', ok: countOf('信号屏蔽器') > 0 || countOf('封印胶带') > 0, hint: '信号屏蔽器或封印胶带至少 1 件' },
    { label: '据点污染低于 40%', ok: (data.value.pollutionRisk || 0) < 40, hint: '高污染据点会增加补给风险' }
  ]
  return { items, percent: Math.round(items.filter(i => i.ok).length / items.length * 100) }
})
const supplyAdvice = computed(() => {
  const inv = data.value.inventory || []
  const has = cat => inv.some(i => i.category === cat && (i.quantity || 0) > 0)
  const advice = []
  if (!has('压制药剂')) advice.push('缺少压制药剂')
  if (!has('信号屏蔽器')) advice.push('缺少信号屏蔽器')
  if (!has('封印胶带')) advice.push('缺少封印胶带')
  if ((status.value.anchors || 0) <= 0) advice.push('意识锚点已耗尽')
  return advice
})

const riskLabel = computed(() => {
  const v = data.value.pollutionRisk || 0
  if (v >= 40) return '高'
  if (v >= 25) return '中'
  if (v >= 10) return '低'
  return '极低'
})
const pollutionClass = computed(() => ({
  高: 'pol-high', 中: 'pol-mid', 低: 'pol-low', 极低: 'pol-min'
}[riskLabel.value]))

// 平面图光点：已安装设施在污染偏高时转红
function isHot(f) { return f.installed === 1 && (data.value.pollutionRisk || 0) >= 40 }
function isRestricted(s) { return s.name?.includes('强效') || s.category === '意识锚点耗材' }
function isUsable(inv) { return inv.category === '压制药剂' || inv.category === '意识锚点耗材' }
function invUseHint(inv) {
  const c = inv.category
  if (c === '驭鬼辅助') return '驾驭时使用'
  if (c === '永久增益') return '常驻生效'
  if (c === '线索') return '已归档'
  return '任务物资'
}
function canBuy(s) {
  const qty = Math.max(1, Math.min(99, Number(qtyMap[s.id]) || 1))
  return (s.stock == null || s.stock > 0) && (data.value.coins || 0) >= (s.price || 0) * qty
}
function goMission() { emit('nav', 'mission') }

async function load() {
  try {
    const [baseData, statusData] = await Promise.all([gxBase(props.username), gxStatus(props.username)])
    data.value = baseData
    status.value = statusData.status || status.value
    syncRestCooldown()
    for (const s of data.value.supplies || []) {
      if (!qtyMap[s.id]) qtyMap[s.id] = 1
    }
  } catch (e) { showToast(e.message) }
}
async function buy(s) {
  const qty = Math.max(1, Math.min(99, Number(qtyMap[s.id]) || 1))
  qtyMap[s.id] = qty
  if (!canBuy(s)) { showToast('诡币不足或物资库存不足'); return }
  busy.value = true
  try {
    const res = await gxBuySupply(props.username, s.id, qty)
    showToast(`已购入「${s.name}」×${qty}，花费 ${res.cost} 诡币`)
    await load()
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}
async function use(inv) {
  busy.value = true
  try {
    const res = await gxUseSupply(props.username, inv.id)
    showToast(res.msg || '已使用')
    await load()
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}
async function toggleFacility(f) {
  busy.value = true
  try {
    const res = await gxToggleFacility(props.username, f.id)
    showToast(res.installed === 1 ? `已安装「${f.name}」` : `已拆除「${f.name}」`)
    await load()
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}
async function doRest() {
  if (!restState.value.available) { showToast(restState.value.reason || '当前无法休息'); return }
  busy.value = true
  try {
    const res = await gxRest(props.username)
    restCooldownSeconds.value = res.cooldownSeconds || 600
    showToast(`休息完成，侵蚀降至 ${res.erosion}% · 已进入 10 分钟冷却`)
    await load()
  } catch (e) { showToast(e.message); await load() } finally { busy.value = false }
}

function syncRestCooldown() {
  restCooldownSeconds.value = Number(data.value.rest?.cooldownSeconds) || 0
  if (restTimer) clearInterval(restTimer)
  restTimer = setInterval(() => {
    restCooldownSeconds.value = Math.max(0, restCooldownSeconds.value - 1)
    if (restCooldownSeconds.value === 0) clearInterval(restTimer)
  }, 1000)
}

onMounted(load)
onUnmounted(() => { if (restTimer) clearInterval(restTimer) })
</script>

<style scoped>
.base-page { background: linear-gradient(180deg, #181b1e 0%, #15181b 100%); min-height: calc(100vh - 48px); }

.coin-pill { padding: 5px 12px; border: 1px solid var(--border); border-radius: 2px; font-size: 12px; color: var(--text-dim); }
.coin-pill b { color: var(--text); font-weight: 600; margin-left: 4px; }
.resource-notice { display: flex; gap: 12px; align-items: center; margin: 14px 0 16px; padding: 10px 13px; border: 1px solid var(--border); border-left: 2px solid var(--cool); background: rgba(91,132,150,.05); font-size: 11px; line-height: 1.7; }
.resource-notice b { flex-shrink: 0; color: var(--cool-soft); font-weight: 500; letter-spacing: 1px; }
.resource-notice span { color: var(--text-dim); }

/* 据点概览 */
.base-overview { display: grid; grid-template-columns: repeat(5, 1fr); gap: 8px; margin-bottom: 16px; }
.overview-item { display: flex; flex-direction: column; gap: 5px; padding: 13px 14px; border: 1px solid var(--border); background: rgba(255,255,255,.018); }
.overview-item > span { color: var(--text-dim); font-size: 10px; letter-spacing: 1px; }
.overview-item b { color: var(--text); font-size: 22px; font-weight: 400; line-height: 1.2; }
.overview-item b i { margin-left: 2px; color: var(--text-dim); font-size: 10px; font-style: normal; }
.overview-item small { color: var(--text-dim); font-size: 10px; }
.overview-item b.erosion-high { color: var(--blood-soft); }
.overview-item b.erosion-mid { color: var(--risk-b); }
.overview-item b.erosion-low { color: var(--text); }

.shop-title-line { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
.supply-class { padding: 1px 5px; border: 1px solid var(--border); border-radius: 2px; color: var(--text-dim); font-size: 9px; }
.supply-class.restricted { color: var(--blood-soft); border-color: rgba(143,53,64,.5); }
.stock-line { display: block; margin-top: 4px; color: var(--text-dim); font-size: 10px; }
.shop-filters { margin: -2px 0 12px; }
.price-stack { display: flex; flex-direction: column; align-items: flex-end; gap: 2px; }
.price-stack small { color: var(--text-dim); font-size: 9px; }
.supply-advice { display: flex; gap: 10px; align-items: flex-start; margin-top: 13px; padding: 9px 11px; border-left: 2px solid var(--risk-c); background: rgba(182,162,94,.05); }
.supply-advice > span { flex-shrink: 0; color: var(--risk-c); font-size: 10px; letter-spacing: 1px; }
.supply-advice p { color: var(--text-dim); font-size: 10px; line-height: 1.6; }
.inv-name { color: var(--text-soft); }
.low-stock { display: block; margin-top: 3px; color: var(--blood-soft); font-size: 9px; }

/* 出发前检查 */
.readiness-panel { border-top: 2px solid var(--border-strong); }
.readiness-panel.ready { border-top-color: var(--success); }
.readiness-panel.danger { border-top-color: var(--blood); }
.readiness-bar { height: 3px; margin-bottom: 12px; background: rgba(255,255,255,.05); }
.readiness-bar > div { height: 100%; background: var(--cool); transition: width .35s ease; }
.readiness-panel.danger .readiness-bar > div { background: var(--blood); }
.check-list { list-style: none; display: flex; flex-direction: column; }
.check-list li { display: flex; gap: 9px; align-items: flex-start; padding: 7px 0; border-bottom: 1px solid var(--border); }
.check-list li:last-child { border-bottom: none; }
.check-mark { width: 16px; height: 16px; flex-shrink: 0; display: grid; place-items: center; border: 1px solid var(--border-strong); color: var(--text-dim); font-size: 10px; }
.check-list li.ok .check-mark { border-color: rgba(111,143,121,.55); color: var(--success); }
.check-list li > div { display: flex; flex-direction: column; gap: 3px; }
.check-list b { color: var(--text-soft); font-size: 11px; font-weight: 500; }
.check-list small { color: var(--text-dim); font-size: 10px; line-height: 1.5; }
.mission-entry { width: 100%; margin-top: 13px; }
.rest-effect { display: flex; align-items: baseline; gap: 10px; margin-bottom: 12px; padding: 9px 11px; border: 1px solid var(--border); }
.rest-effect span { color: var(--text-dim); font-size: 10px; }
.rest-effect b { color: var(--cool-soft); font-size: 13px; font-weight: 500; }
.rest-effect small { margin-left: auto; color: var(--text-dim); font-size: 9px; }

/* 商店：一行一条 */
.shop-list { display: flex; flex-direction: column; }
.shop-item {
  display: flex; align-items: center; gap: 12px;
  padding: 11px 4px; border-bottom: 1px solid var(--border);
}
.shop-item:last-child { border-bottom: none; }
.line-icon {
  width: 22px; height: 22px; flex-shrink: 0; position: relative;
  border: 1px solid var(--border-strong); border-radius: 2px;
}
.line-icon::before, .line-icon::after { content: ""; position: absolute; background: var(--primary); }
.line-icon::before { left: 5px; right: 5px; top: 10px; height: 1px; }
.line-icon::after { top: 5px; bottom: 5px; left: 10px; width: 1px; }
.shop-info { flex: 1; min-width: 0; }
.shop-info h4 { font-size: 12px; color: var(--text); font-weight: 600; }
.shop-info p { font-size: 11px; color: var(--text-dim); margin-top: 3px; }
.shop-buy { display: flex; align-items: center; gap: 7px; }
.shop-price { color: var(--text-soft); font-size: 12px; min-width: 34px; text-align: right; }
.shop-price::after { content: " 币"; color: var(--text-dim); font-size: 10px; }
.qty-input { width: 42px; padding: 4px 5px; border: 1px solid var(--border); border-radius: 2px; background: var(--card-input); color: var(--text); font-family: inherit; font-size: 12px; text-align: center; }

/* 仓库表格 */
.inv-table { width: 100%; border-collapse: collapse; font-size: 12px; }
.inv-table th { text-align: left; padding: 8px 6px; color: var(--text-dim); font-weight: 400; font-size: 11px; border-bottom: 1px solid var(--border-strong); }
.inv-table td { padding: 9px 6px; color: var(--text-soft); border-bottom: 1px solid var(--border); }
.inv-table tr:last-child td { border-bottom: none; }
.inv-table .cat { color: var(--text-dim); }
.inv-table .num { text-align: right; }
.inv-table .dash { color: var(--text-dim); }

/* 据点简易平面图 */
.floorplan { padding: 14px; border: 1px solid var(--border); border-radius: 2px; background: rgba(0,0,0,.16); margin-bottom: 16px; }
.fp-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
.fp-cell {
  position: relative; min-height: 60px; display: flex; flex-direction: column;
  align-items: center; justify-content: center; gap: 7px;
  border: 1px dashed var(--border); border-radius: 2px;
}
.fp-node { width: 9px; height: 9px; border-radius: 50%; background: #3b4146; border: 1px solid var(--border-strong); transition: background .4s ease, box-shadow .4s ease; }
.fp-cell.node-on .fp-node { background: var(--cool); box-shadow: 0 0 8px rgba(91,132,150,.8); border-color: var(--cool-soft); }
.fp-cell.node-hot .fp-node { background: var(--blood); box-shadow: 0 0 8px rgba(143,53,64,.85); border-color: var(--blood-soft); }
.fp-label { font-size: 10px; color: var(--text-dim); }
.fp-self-mark { width: 12px; height: 12px; border: 1px solid var(--primary); transform: rotate(45deg); }
.fp-legend { display: flex; gap: 16px; margin-top: 12px; font-size: 10px; color: var(--text-dim); flex-wrap: wrap; }
.fp-legend span { display: inline-flex; align-items: center; gap: 5px; }
.lg { width: 7px; height: 7px; border-radius: 50%; display: inline-block; }
.lg.cool { background: var(--cool); }
.lg.off { background: #3b4146; }
.lg.hot { background: var(--blood); }

.pollution-head { display: flex; justify-content: space-between; font-size: 12px; color: var(--text-soft); margin-bottom: 8px; }
.pollution-head b { font-size: 12px; font-weight: 600; }
.pol-high { color: #b25c66; }
.pol-mid { color: var(--risk-b); }
.pol-low { color: var(--risk-c); }
.pol-min { color: var(--success); }
.pollution-bar { height: 4px; background: rgba(255,255,255,.05); border-radius: 2px; overflow: hidden; margin-bottom: 14px; }
.pollution-fill { height: 100%; background: var(--primary); transition: width .4s ease; }

.facility-list { list-style: none; display: flex; flex-direction: column; }
.facility-row { display: flex; align-items: center; gap: 12px; padding: 9px 2px; border-bottom: 1px solid var(--border); }
.facility-row:last-child { border-bottom: none; }
.facility-info { flex: 1; display: flex; flex-direction: column; gap: 3px; }
.facility-info strong { color: var(--text); font-size: 12px; font-weight: 500; }
.facility-info span { color: var(--text-dim); font-size: 11px; }

/* 休息按钮：低调冷蓝 */
.rest-panel { background: rgba(91,132,150,.05); }
.rest-desc { color: var(--text-soft); font-size: 12px; line-height: 1.7; margin-bottom: 14px; }
.rest-btn {
  width: 100%; padding: 9px; border: 1px solid rgba(91,132,150,.55); border-radius: 2px;
  background: rgba(91,132,150,.12); color: var(--cool-soft);
  font-family: inherit; font-size: 12px; letter-spacing: 1px; cursor: pointer;
  transition: background .25s ease;
}
.rest-btn:hover:not(:disabled) { background: rgba(91,132,150,.22); }
.rest-btn:disabled { opacity: .4; cursor: not-allowed; }
.rest-rules { display: flex; flex-wrap: wrap; gap: 8px 14px; margin-bottom: 12px; color: var(--text-dim); font-size: 10px; }
.rest-rules b { color: var(--text-soft); font-weight: 500; }
.rest-status { margin-bottom: 10px; color: var(--success); font-size: 11px; }
.rest-status.warning { color: var(--risk-b); }
.rest-panel.rest-blocked { border-color: rgba(143,53,64,.55); }
.rest-panel.rest-blocked .rest-status { color: var(--blood-soft); }

@media (max-width: 1020px) {
  .base-overview { grid-template-columns: repeat(3, 1fr); }
}
@media (max-width: 780px) {
  .base-overview { grid-template-columns: repeat(2, 1fr); }
  .shop-item { align-items: flex-start; flex-wrap: wrap; }
  .shop-buy { width: 100%; justify-content: flex-end; padding-top: 7px; border-top: 1px dashed var(--border); }
  .inv-table th:nth-child(2), .inv-table td:nth-child(2) { display: none; }
}
</style>
