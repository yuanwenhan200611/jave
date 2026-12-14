<template>
  <div class="gx-page relic-page">
    <SectNav active="relic" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>诡物</h1>
        <p>驾驭诡物可获得力量，侵蚀与灵异平衡从未停止 —— 谨慎切换</p>
      </div>
    </header>

    <!-- 获取途径：说明诡物并非凭空获得 -->
    <section class="gx-panel acquisition-panel">
      <div class="gx-panel-title">诡物获取途径 <span class="gx-sub">力量必有来源，也必有代价</span></div>
      <div class="acquisition-grid">
        <div><b>鬼域拾取</b><span>发现并回收封印诡器</span></div>
        <div><b>破译制衡</b><span>在规则窗口期内完成驾驭</span></div>
        <div><b>积分兑换</b><span>兑换官方登记收容物</span></div>
        <div><b>旧收容点</b><span>探索废弃设施遗留诡物</span></div>
        <div><b>危险交易</b><span>与有意识诡异交换</span></div>
      </div>
    </section>

    <!-- 灵异平衡面板：多诡互相制衡 -->
    <section class="gx-panel balance-panel" :class="'bal-' + balance.state">
      <div class="gx-panel-title">灵异平衡 <span class="gx-sub">多诡互相制衡可延缓鬼化，属性冲突则侵蚀爆发</span></div>
      <div class="balance-row">
        <div class="balance-state">
          <span class="balance-caption">当前平衡</span>
          <b :class="'bal-' + balance.state">{{ balance.state }}</b>
        </div>
        <div class="balance-metrics">
          <span>驾驭数量 <b>{{ balance.activeCount || 0 }} / {{ data.maxActive || 3 }}</b></span>
          <span>制衡对 <b class="pos">{{ balance.restrainPairs || 0 }}</b></span>
          <span>冲突对 <b class="neg">{{ balance.conflictPairs || 0 }}</b></span>
          <span>每回合侵蚀 <b :class="(balance.growthPerTurn||0) >= 5 ? 'neg' : ''">+{{ balance.growthPerTurn || 0 }}%</b></span>
        </div>
      </div>
      <p v-if="data.conflict" class="balance-warn">平衡濒临崩坏：侵蚀增速显著提升，请封存属性冲突的诡物。</p>
      <p v-else-if="balance.restrainPairs > 0" class="balance-good">制衡生效：诡物间互相牵制，侵蚀增速被压低。</p>
    </section>

    <!-- 驾驭中 -->
    <section class="gx-panel">
      <div class="gx-panel-title">驾驭中 <span class="gx-sub">同时最多驾驭 {{ data.maxActive || 3 }} 件</span></div>
      <p v-if="!data.active?.length" class="gx-empty">当前未驾驭任何诡物</p>
      <div v-else class="gx-grid">
        <div v-for="r in data.active" :key="r.id" class="gx-card relic-card" :class="['er-line-' + r.erosionRate]">
          <div class="relic-head">
            <h3>{{ r.name }}</h3>
            <span v-if="r.element" class="element-badge">{{ r.element }}</span>
            <span class="balance-badge" :class="'bal-' + r.balance">{{ r.balance }}</span>
          </div>
          <p class="relic-ability">{{ r.ability || '未知' }}</p>
          <div class="relic-metrics">
            <span>侵蚀增速 <b :class="'rate-' + r.erosionRate">{{ r.erosionRate }}</b></span>
            <span>平衡适配 <b>{{ r.balance }}</b></span>
          </div>
          <p class="relic-taboo"><span>禁忌</span>{{ r.rules || '规则尚未完全破译，请谨慎使用。' }}</p>
          <div class="relic-actions">
            <button type="button" class="gx-btn gx-btn-sm" @click="openRules(r)">规则详情</button>
            <button type="button" class="gx-btn gx-btn-sm" @click="doStore(r, '封存')">解除驾驭</button>
            <button type="button" class="gx-btn gx-btn-sm" @click="doStore(r, '仓库')">存入仓库</button>
          </div>
        </div>
      </div>
    </section>

    <!-- 仓库 -->
    <section class="gx-panel" :class="{ 'cap-full': data.full }">
      <div class="gx-panel-title">
        诡物仓库 <span class="gx-sub">容量 {{ data.used || 0 }} / {{ data.capacity }}</span>
      </div>
      <div class="capacity-bar"><div class="capacity-fill" :style="{ width: capacityPct + '%' }"></div></div>
      <p v-if="data.full" class="warn-text">仓库已达容量上限，无法继续存入</p>
      <p v-if="!data.warehouse?.length" class="gx-empty">仓库空无一物</p>
      <div v-else class="gx-grid">
        <div v-for="r in data.warehouse" :key="r.id" class="gx-card relic-card" :class="['er-line-' + r.erosionRate]">
          <div class="relic-head">
            <h3>{{ r.name }}</h3>
            <span v-if="r.element" class="element-badge">{{ r.element }}</span>
            <span class="gx-badge gx-tag-plain">{{ r.state }}</span>
          </div>
          <p class="relic-ability">{{ r.ability || '未知' }}</p>
          <div class="relic-metrics">
            <span>侵蚀增速 <b :class="'rate-' + r.erosionRate">{{ r.erosionRate }}</b></span>
            <span>平衡适配 <b>{{ r.balance }}</b></span>
          </div>
          <p class="relic-taboo"><span>禁忌</span>{{ r.rules || '规则尚未完全破译，请谨慎使用。' }}</p>
          <div class="relic-actions">
            <button type="button" class="gx-btn gx-btn-sm" @click="openRules(r)">规则详情</button>
            <button type="button" class="gx-btn gx-btn-primary gx-btn-sm" @click="doSwitch(r)">切换驾驭</button>
          </div>
        </div>
      </div>
    </section>

    <!-- 规则详情弹层：机密文档排版 -->
    <div v-if="ruleDetail" class="gx-overlay" @click.self="ruleDetail = null">
      <div class="gx-modal classified">
        <button class="gx-modal-close" @click="ruleDetail = null">×</button>
        <div class="classified-mark">机密 · 仅限调查员本人</div>
        <h3>{{ ruleDetail.name }} · 规则详情</h3>
        <dl class="gx-desc">
          <dt>能力</dt><dd>{{ ruleDetail.ability }}</dd>
          <dt>灵异属性</dt><dd>{{ ruleDetail.element || '未知' }}</dd>
          <dt>侵蚀增速</dt><dd>{{ ruleDetail.erosionRate }}</dd>
          <dt>灵异平衡</dt><dd>{{ ruleDetail.balance }}</dd>
          <dt>当前状态</dt><dd>{{ ruleDetail.state }}</dd>
        </dl>
        <div class="gx-content">{{ ruleDetail.rules || '（规则尚未完全破译，使用时请格外小心）' }}</div>
        <div class="gx-modal-actions"><button type="button" class="gx-btn" @click="ruleDetail = null">关闭</button></div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import { gxRelics, gxSwitchRelic, gxStoreRelic, gxRelicDetail } from '../api/gx'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()

const data = ref({ active: [], warehouse: [], capacity: 5, used: 0, full: false, conflict: false, maxActive: 3, balance: {} })
const ruleDetail = ref(null)
const balance = computed(() => data.value.balance || {})

const capacityPct = computed(() => {
  const cap = data.value.capacity || 5
  return Math.min(100, Math.round(((data.value.used || 0) / cap) * 100))
})

async function load() {
  try { data.value = await gxRelics(props.username) } catch (e) { showToast(e.message) }
}
async function doSwitch(r) {
  try {
    const res = await gxSwitchRelic(props.username, r.id)
    showToast(`已驾驭「${r.name}」${res.erosionAdd ? ` · 侵蚀 +${res.erosionAdd}%` : ''}`)
    await load()
  } catch (e) { showToast(e.message) }
}
async function doStore(r, state) {
  try {
    await gxStoreRelic(props.username, r.id, state)
    showToast(`「${r.name}」已${state}`)
    await load()
  } catch (e) { showToast(e.message) }
}
async function openRules(r) {
  try { ruleDetail.value = await gxRelicDetail(props.username, r.id) } catch (e) { showToast(e.message) }
}

onMounted(load)
</script>

<style scoped>
.relic-page { background: linear-gradient(180deg, #121416 0%, #0f1113 100%); min-height: calc(100vh - 48px); }

.conflict-alert {
  padding: 10px 16px; margin: 14px 0 18px;
  border: 1px solid rgba(143,53,64,.55); border-left: 2px solid var(--blood);
  border-radius: 2px; background: rgba(143,53,64,.08);
  color: var(--blood-soft); font-size: 12px; letter-spacing: .5px;
}

/* 灵异平衡面板 */
.balance-panel { margin-top: 14px; }
.balance-row { display: flex; align-items: center; gap: 28px; flex-wrap: wrap; }
.balance-state { display: flex; flex-direction: column; gap: 5px; }
.balance-caption { font-size: 10px; letter-spacing: 2px; color: var(--text-dim); }
.balance-state b { font-size: 20px; letter-spacing: 3px; font-weight: 500; }
.balance-state b.bal-稳定 { color: var(--success); }
.balance-state b.bal-波动 { color: var(--risk-c); }
.balance-state b.bal-临界 { color: var(--risk-b); }
.balance-state b.bal-失控 { color: var(--blood-soft); }
.balance-metrics { display: flex; gap: 20px; flex-wrap: wrap; font-size: 11px; color: var(--text-dim); }
.balance-metrics b { color: var(--text); font-weight: 600; }
.balance-metrics b.pos { color: var(--success); }
.balance-metrics b.neg { color: var(--blood-soft); }
.balance-warn { margin-top: 12px; font-size: 11px; color: var(--blood-soft); }
.balance-good { margin-top: 12px; font-size: 11px; color: var(--success); }
.element-badge { font-size: 10px; color: var(--cool-soft); border: 1px solid rgba(91,132,150,.4); padding: 1px 6px; border-radius: 2px; flex-shrink: 0; }

/* 卡片顶部渐变线：随侵蚀增速由灰转亮红 */
.relic-card { display: flex; flex-direction: column; padding-top: 17px; overflow: hidden; }
.relic-card::before {
  content: ""; position: absolute; top: 0; left: 0; right: 0; height: 2px;
  background: linear-gradient(90deg, rgba(125,43,53,.05), rgba(125,43,53,.05));
}
.relic-card.er-line-低::before { background: linear-gradient(90deg, transparent, rgba(120,130,136,.45), transparent); }
.relic-card.er-line-中::before { background: linear-gradient(90deg, transparent, rgba(162,74,79,.55), transparent); }
.relic-card.er-line-高::before { background: linear-gradient(90deg, transparent, rgba(178,70,78,.85), transparent); }
.relic-card.er-line-极高::before { background: linear-gradient(90deg, transparent, #c04552, transparent); box-shadow: 0 1px 8px rgba(192,69,82,.5); }

.relic-head { display: flex; align-items: center; justify-content: space-between; gap: 10px; }
.relic-head h3 { font-size: 13px; color: var(--text); font-weight: 600; }
.balance-badge { font-size: 11px; padding: 2px 7px; border: 1px solid var(--border); border-radius: 2px; flex-shrink: 0; }
.bal-稳定 { color: var(--success); border-color: rgba(111,143,121,.45); }
.bal-波动 { color: var(--risk-c); border-color: rgba(182,162,94,.45); }
.bal-临界 { color: var(--risk-b); border-color: rgba(189,138,86,.45); }
.bal-失控 { color: var(--blood-soft); border-color: rgba(143,53,64,.6); }
.relic-ability { color: var(--text); font-size: 12px; margin-top: 12px; line-height: 1.6; }
.relic-metrics { display: flex; gap: 18px; margin-top: 10px; padding-top: 9px; border-top: 1px solid var(--border); font-size: 11px; color: var(--text-dim); flex-wrap: wrap; }
.relic-metrics b { font-weight: 600; }
.rate-低 { color: var(--text-soft); }
.rate-中 { color: var(--risk-c); }
.rate-高 { color: var(--risk-b); }
.rate-极高 { color: var(--blood-soft); }
.relic-actions { display: flex; gap: 7px; margin-top: 13px; flex-wrap: wrap; }
.relic-taboo { margin-top: 10px; padding: 8px 9px; border-left: 2px solid rgba(143,53,64,.55); background: rgba(143,53,64,.055); color: var(--text-dim); font-size: 10px; line-height: 1.65; }
.relic-taboo span { display: block; margin-bottom: 2px; color: var(--blood-soft); font-size: 10px; letter-spacing: 1px; }

.acquisition-grid { display: grid; grid-template-columns: repeat(5, 1fr); gap: 8px; }
.acquisition-grid > div { display: flex; flex-direction: column; gap: 5px; padding: 10px; border: 1px solid var(--border); background: rgba(255,255,255,.018); }
.acquisition-grid b { color: var(--text-soft); font-size: 11px; font-weight: 500; }
.acquisition-grid span { color: var(--text-dim); font-size: 10px; line-height: 1.55; }
@media (max-width: 900px) { .acquisition-grid { grid-template-columns: repeat(2, 1fr); } }
@media (max-width: 520px) { .acquisition-grid { grid-template-columns: 1fr; } }

.capacity-bar { height: 4px; background: rgba(255,255,255,.05); border-radius: 2px; overflow: hidden; margin-bottom: 13px; }
.capacity-fill { height: 100%; background: var(--primary); transition: width .4s ease; }
.cap-full .capacity-bar { box-shadow: 0 0 0 1px var(--blood); animation: cap-warn 3s ease-in-out infinite; }
.cap-full .capacity-fill { background: var(--blood); }
@keyframes cap-warn { 0%,100% { box-shadow: 0 0 0 1px rgba(143,53,64,.4); } 50% { box-shadow: 0 0 0 1px rgba(178,86,96,.9); } }
.warn-text { color: var(--blood-soft); font-size: 11px; margin: -5px 0 12px; }

/* 机密文档弹层 */
.classified { border-left: 3px solid var(--blood); }
.classified-mark {
  display: inline-block; float: right; font-size: 10px; letter-spacing: 2px;
  color: var(--blood-soft); border: 1px solid var(--blood); padding: 2px 8px; border-radius: 2px;
}
</style>
