<template>
  <div class="gx-page relic-page">
    <SectNav active="relic" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>诡物</h1>
        <p>驾驭诡物可获得力量，侵蚀与灵异平衡从未停止 —— 谨慎切换</p>
      </div>
    </header>

    <!-- 冲突预警：暗红细线，不闪烁 -->
    <div v-if="data.conflict" class="conflict-alert">
      多诡冲突预警：当前存在多件驾驭诡物或高危共振，侵蚀增速显著提升，请封存多余诡物。
    </div>

    <!-- 驾驭中 -->
    <section class="gx-panel">
      <div class="gx-panel-title">驾驭中 <span class="gx-sub">同时最多驾驭 1 件</span></div>
      <p v-if="!data.active?.length" class="gx-empty">当前未驾驭任何诡物</p>
      <div v-else class="gx-grid">
        <div v-for="r in data.active" :key="r.id" class="gx-card relic-card" :class="['er-line-' + r.erosionRate]">
          <div class="relic-head">
            <h3>{{ r.name }}</h3>
            <span class="balance-badge" :class="'bal-' + r.balance">{{ r.balance }}</span>
          </div>
          <p class="relic-ability">{{ r.ability || '未知' }}</p>
          <div class="relic-metrics">
            <span>侵蚀增速 <b :class="'rate-' + r.erosionRate">{{ r.erosionRate }}</b></span>
            <span>灵异平衡 <b>{{ r.balance }}</b></span>
          </div>
          <div class="relic-actions">
            <button type="button" class="gx-btn gx-btn-sm" @click="openRules(r)">规则详情</button>
            <button type="button" class="gx-btn gx-btn-sm" @click="doStore(r, '封存')">临时封存</button>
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
            <span class="gx-badge gx-tag-plain">{{ r.state }}</span>
          </div>
          <p class="relic-ability">{{ r.ability || '未知' }}</p>
          <div class="relic-metrics">
            <span>侵蚀增速 <b :class="'rate-' + r.erosionRate">{{ r.erosionRate }}</b></span>
          </div>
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

const data = ref({ active: [], warehouse: [], capacity: 5, used: 0, full: false, conflict: false })
const ruleDetail = ref(null)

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
