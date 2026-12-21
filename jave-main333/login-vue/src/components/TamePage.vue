<template>
  <div class="gx-page tame-page">
    <SectNav active="tame" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>驭诡</h1>
        <p>驾驭诡异可获得力量，但它会记住你 —— 每动用一次，侵蚀就更快一分</p>
      </div>
    </header>

    <!-- 拼图平衡面板：相对属性凑齐维持平衡 -->
    <section class="gx-panel puzzle-panel">
      <div class="gx-panel-title">
        灵异拼图 <span class="gx-sub">同时驾驭相对属性以互相制衡，抵消侵蚀增速</span>
      </div>
      <div class="puzzle-progress">
        <span class="puzzle-count">{{ puzzle.done || 0 }} / {{ puzzle.total || 3 }}</span>
        <div class="puzzle-track">
          <div v-for="(p, i) in puzzle.pairs || []" :key="i"
               class="puzzle-slot" :class="{ lit: p.lit }">
            <span>{{ p.a }}</span><i>↔</i><span>{{ p.b }}</span>
          </div>
        </div>
        <span v-if="puzzle.complete" class="puzzle-perfect">拼图完整 · 侵蚀增速被大幅压制</span>
      </div>
      <p v-if="puzzle.complete" class="balance-good">制衡闭环已成：三对相对诡异互相牵制，平衡稳定。</p>
      <p v-else class="balance-tip">凑齐 火↔影 / 时↔梦 / 血↔雾 中的每一对，可点亮一格拼图、降低侵蚀增速。</p>
      <p v-if="balance.manuscriptCut > 0" class="balance-good">📜 王小明手稿常驻生效：每回合侵蚀增速额外 -{{ balance.manuscriptCut }} 点。</p>
    </section>

    <!-- 侵蚀增速警告 -->
    <section v-if="(balance.growthPerTurn || 0) > 0" class="gx-panel growth-warn-panel">
      <div class="growth-line">
        <span>当前每回合侵蚀增速</span>
        <b :class="(balance.growthPerTurn||0) >= 5 ? 'neg' : ''">+{{ balance.growthPerTurn || 0 }}%</b>
        <span class="growth-note">频繁动用诡异力量会推高各项侵蚀档位，进而加快增速</span>
      </div>
    </section>

    <!-- 驾驭中 -->
    <section class="gx-panel">
      <div class="gx-panel-title">驾驭中 <span class="gx-sub">最多同时驾驭 {{ data.maxActive || 6 }} 只</span></div>
      <p v-if="!data.active?.length" class="gx-empty">尚未驾驭任何诡异。进入鬼域破译规则后，可尝试驾驭本源诡异。</p>
      <div v-else class="gx-grid">
        <div v-for="t in data.active" :key="t.id" class="gx-card tamed-card" :class="'er-' + t.erosionRate">
          <div class="tamed-head">
            <span class="tamed-icon">{{ t.icon || '👁' }}</span>
            <div class="tamed-title">
              <h3>{{ t.name }}</h3>
              <span class="tamed-meta">{{ t.riskLevel }} 级 · {{ t.element || '无属性' }}</span>
            </div>
            <span class="rate-badge" :class="'er-' + t.erosionRate">增速 {{ t.erosionRate }}</span>
          </div>
          <p class="tamed-ability">{{ t.ability || '未知能力' }}</p>
          <p class="tamed-passive">被动 · {{ t.passive || '无记录' }}</p>
          <div class="tamed-stats">
            <span>熟练度 <b>Lv.{{ t.powerLevel || 1 }}</b></span>
            <span>动用次数 <b>{{ t.useCount || 0 }}</b></span>
          </div>
          <p class="tamed-taboo"><span>禁忌</span>{{ t.taboo || '代价未知，谨慎动用。' }}</p>
          <div class="tamed-actions">
            <button type="button" class="gx-btn gx-btn-primary gx-btn-sm" @click="askExert(t)">动用力量</button>
            <button type="button" class="gx-btn gx-btn-sm" @click="doSeal(t, '封存')">封存</button>
          </div>
        </div>
      </div>
    </section>

    <!-- 封存区 -->
    <section v-if="data.sealed?.length" class="gx-panel">
      <div class="gx-panel-title">封存 <span class="gx-sub">封存后不再参与制衡，也不会加速侵蚀</span></div>
      <div class="gx-grid">
        <div v-for="t in data.sealed" :key="t.id" class="gx-card tamed-card sealed">
          <div class="tamed-head">
            <span class="tamed-icon">{{ t.icon || '👁' }}</span>
            <div class="tamed-title">
              <h3>{{ t.name }}</h3>
              <span class="tamed-meta">{{ t.riskLevel }} 级 · {{ t.element || '无属性' }}</span>
            </div>
            <span class="gx-badge gx-tag-plain">封存</span>
          </div>
          <div class="tamed-actions">
            <button type="button" class="gx-btn gx-btn-sm" @click="doSeal(t, '驾驭中')">重新驾驭</button>
          </div>
        </div>
      </div>
    </section>

    <!-- 驭鬼辅助道具说明 -->
    <section class="gx-panel">
      <div class="gx-panel-title">驭鬼辅助 <span class="gx-sub">在鬼域"尝试驾驭"时可消耗，提升成功率、削减反噬</span></div>
      <p v-if="!data.assists?.length" class="gx-empty">仓库中暂无驭鬼辅助道具，可前往据点采购。</p>
      <div v-else class="assist-grid">
        <div v-for="a in data.assists" :key="a.id" class="assist-item">
          <span class="assist-icon">{{ a.icon }}</span>
          <div>
            <b>{{ a.name }}</b>
            <span class="assist-effect" v-if="assistEffect(a.name)">{{ assistEffect(a.name) }}</span>
            <span>持有 ×{{ a.quantity }}</span>
          </div>
        </div>
      </div>
      <p class="assist-hint">提示：驭鬼契机 无法通过据点购买，只能在鬼当铺以对等任务换来。驾驭失败的概率始终很高，道具只能提高胜算、无法保证成功（成功率封顶 90%）。</p>
    </section>

    <!-- 动用力量二次确认 -->
    <div v-if="exertTarget" class="gx-overlay" @click.self="exertTarget = null">
      <div class="gx-modal confirm-modal">
        <button class="gx-modal-close" @click="exertTarget = null">×</button>
        <h3>动用诡异力量</h3>
        <p class="confirm-text">
          确定动用「{{ exertTarget.name }}」的力量吗？
        </p>
        <p class="exert-warn">
          警告：动用会立即增加侵蚀，并使该诡异的侵蚀增速上升一档（{{ exertTarget.erosionRate }} → {{ nextRate(exertTarget.erosionRate) }}）。
          使用越频繁，侵蚀越快。
        </p>
        <div class="gx-modal-actions">
          <button type="button" class="gx-btn" @click="exertTarget = null">放弃</button>
          <button type="button" class="gx-btn gx-btn-primary" :disabled="busy" @click="confirmExert">仍然动用</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import { gxTamed, gxSealGhost, gxExertGhost } from '../api/gx'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()

const data = ref({ active: [], sealed: [], assists: [], puzzle: { done: 0, total: 3, pairs: [] }, balance: {} })
const puzzle = computed(() => data.value.puzzle || {})
const balance = computed(() => data.value.balance || {})
const exertTarget = ref(null)
const busy = ref(false)

/** 驭鬼辅助道具真实效用（与后端 GxService.tameGhost / balanceOf 一致） */
function assistEffect(name) {
  const n = name || ''
  if (n.includes('契机')) return '驾驭成功率 +40% · 反噬减免 18（一次性）'
  if (n.includes('鬼墨')) return '驾驭成功率 +25% · 反噬减免 12'
  if (n.includes('稳定器')) return '驾驭成功率 +18% · 反噬减免 8'
  if (n.includes('手稿')) return '常驻增益 · 每回合侵蚀增速 -2（永久）'
  return ''
}

const RATE_LADDER = ['极低', '低', '中', '高', '极高']
function nextRate(r) {
  const i = RATE_LADDER.indexOf(r)
  return RATE_LADDER[Math.min(RATE_LADDER.length - 1, (i < 0 ? 0 : i) + 1)]
}

async function load() {
  try { data.value = await gxTamed(props.username) } catch (e) { showToast(e.message) }
}

function askExert(t) { exertTarget.value = t }

async function confirmExert() {
  if (busy.value || !exertTarget.value) return
  busy.value = true
  const t = exertTarget.value
  try {
    const res = await gxExertGhost(props.username, t.id)
    showToast(`侵蚀 +${res.erosionDelta}% · 增速升至 ${res.erosionRate}` + (res.ghostified ? ' · 意识正在消散' : ''))
    exertTarget.value = null
    await load()
  } catch (e) { showToast(e.message) } finally { busy.value = false }
}

async function doSeal(t, state) {
  try {
    const res = await gxSealGhost(props.username, t.id, state)
    showToast(`「${t.name}」已${state}` + (res.balance ? ` · 平衡 ${res.balance.state}` : ''))
    await load()
  } catch (e) { showToast(e.message) }
}

onMounted(load)
</script>

<style scoped>
.tame-page { background: linear-gradient(180deg, #121416 0%, #0f1113 100%); min-height: calc(100vh - 48px); }

/* 拼图面板 */
.puzzle-progress { display: flex; align-items: center; gap: 16px; flex-wrap: wrap; }
.puzzle-count { font-size: 18px; letter-spacing: 2px; color: var(--text); font-weight: 600; }
.puzzle-track { display: flex; gap: 8px; flex-wrap: wrap; }
.puzzle-slot {
  display: inline-flex; align-items: center; gap: 6px; padding: 5px 10px;
  border: 1px solid var(--border); border-radius: 2px; font-size: 11px; color: var(--text-dim);
}
.puzzle-slot i { font-style: normal; color: var(--text-dim); }
.puzzle-slot.lit { border-color: rgba(111,143,121,.55); color: var(--success); background: rgba(111,143,121,.08); }
.puzzle-slot.lit i { color: var(--success); }
.puzzle-perfect { font-size: 11px; color: var(--success); }
.balance-good { margin-top: 12px; font-size: 11px; color: var(--success); }
.balance-tip { margin-top: 12px; font-size: 11px; color: var(--text-dim); }

/* 侵蚀增速警告 */
.growth-warn-panel { border-left: 2px solid var(--blood); }
.growth-line { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; font-size: 12px; color: var(--text-soft); }
.growth-line b { font-size: 16px; color: var(--risk-b); }
.growth-line b.neg { color: var(--blood-soft); }
.growth-note { font-size: 10px; color: var(--text-dim); }

/* 驾驭诡异卡片 */
.tamed-card { display: flex; flex-direction: column; padding-top: 15px; position: relative; overflow: hidden; }
.tamed-card::before {
  content: ""; position: absolute; top: 0; left: 0; right: 0; height: 2px;
  background: linear-gradient(90deg, transparent, rgba(162,74,79,.55), transparent);
}
.tamed-card.er-极高::before { background: linear-gradient(90deg, transparent, #c04552, transparent); box-shadow: 0 1px 8px rgba(192,69,82,.5); }
.tamed-card.sealed::before { background: linear-gradient(90deg, transparent, rgba(125,43,53,.05), transparent); box-shadow: none; }
.tamed-head { display: flex; align-items: center; gap: 10px; }
.tamed-icon { font-size: 20px; flex-shrink: 0; }
.tamed-title { display: flex; flex-direction: column; gap: 2px; }
.tamed-title h3 { font-size: 13px; font-weight: 600; color: var(--text); }
.tamed-meta { font-size: 10px; color: var(--text-dim); }
.rate-badge { margin-left: auto; font-size: 10px; padding: 2px 7px; border: 1px solid var(--border); border-radius: 2px; color: var(--text-dim); flex-shrink: 0; }
.rate-badge.er-高 { color: var(--risk-b); border-color: rgba(189,138,86,.45); }
.rate-badge.er-极高 { color: var(--blood-soft); border-color: rgba(143,53,64,.6); }
.tamed-ability { color: var(--text); font-size: 12px; margin-top: 12px; line-height: 1.6; }
.tamed-passive { color: var(--text-dim); font-size: 10px; margin-top: 5px; line-height: 1.6; }
.tamed-stats { display: flex; gap: 16px; margin-top: 10px; padding-top: 9px; border-top: 1px solid var(--border); font-size: 11px; color: var(--text-dim); }
.tamed-stats b { color: var(--text); font-weight: 600; }
.tamed-taboo { margin-top: 10px; padding: 8px 9px; border-left: 2px solid rgba(143,53,64,.55); background: rgba(143,53,64,.055); color: var(--text-dim); font-size: 10px; line-height: 1.65; }
.tamed-taboo span { display: block; margin-bottom: 2px; color: var(--blood-soft); font-size: 10px; letter-spacing: 1px; }
.tamed-actions { display: flex; gap: 7px; margin-top: 13px; flex-wrap: wrap; }

/* 辅助道具 */
.assist-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 8px; }
.assist-item { display: flex; align-items: center; gap: 10px; padding: 10px; border: 1px solid var(--border); background: rgba(255,255,255,.018); }
.assist-icon { font-size: 18px; }
.assist-item div { display: flex; flex-direction: column; gap: 3px; }
.assist-item b { font-size: 12px; color: var(--text-soft); font-weight: 500; }
.assist-item span { font-size: 10px; color: var(--text-dim); }
.assist-effect { color: var(--success) !important; font-size: 9.5px !important; }
.assist-hint { margin-top: 12px; font-size: 10px; line-height: 1.7; color: var(--text-dim); }

/* 动用力量确认 */
.exert-warn { margin-top: 12px; padding: 10px 12px; border-left: 2px solid var(--blood); background: rgba(143,53,64,.07); color: var(--blood-soft); font-size: 12px; line-height: 1.7; }
</style>
