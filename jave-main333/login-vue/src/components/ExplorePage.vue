<template>
  <div class="gx-page explore-page">
    <SectNav active="explore" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>探索鬼域</h1>
        <p>三域并存 —— 低阶可契约收服，鬼当铺只做生死交易，禁忌之地高风险高回报</p>
      </div>
    </header>

    <!-- 三分区标签 -->
    <div class="zone-tabs">
      <button type="button" class="zone-tab" :class="['zt-' + z.key, { on: activeZone === z.key }]"
              v-for="z in zones" :key="z.key" @click="activeZone = z.key">
        <span class="zt-icon">{{ z.icon }}</span>
        <span class="zt-label">{{ z.label }}</span>
        <span class="zt-count">{{ countOf(z.key) }}</span>
      </button>
    </div>

    <div v-if="error" class="gx-empty">{{ error }}</div>
    <div v-else-if="loading" class="gx-empty">正在接入鬼域坐标…</div>

    <template v-else>
      <!-- ============ 分区一：可探索鬼域 ============ -->
      <section v-if="activeZone === 'explore'" class="zone-section">
        <div class="zone-intro zi-explore">
          <b>可探索鬼域</b>
          <span>游荡大量低阶诡异，破解杀人规则即可尝试契约收服，风险较低。适合积累经验与契约本钱。</span>
        </div>
        <div class="gx-grid">
          <div v-for="r in data.explore" :key="r.code" class="gx-card realm-card rc-explore">
            <div class="realm-head">
              <span class="realm-icon">{{ r.icon }}</span>
              <div class="realm-title">
                <h3>{{ r.name }}</h3>
                <span class="realm-meta">{{ r.code }} · {{ r.location }}</span>
              </div>
              <span class="gx-badge gx-risk" :class="riskClass(r.riskLevel)">{{ r.riskLevel }}</span>
            </div>
            <p class="realm-ghost"><span>游荡</span>{{ r.ghostDesc }}（{{ r.ghostCount }}）</p>
            <p class="realm-intro">{{ r.intro }}</p>
            <div class="realm-rule"><span>杀人规则</span>{{ r.ruleHint }}</div>
            <div class="realm-contract"><span>契约收服</span>{{ r.contractHint }}</div>
            <div class="realm-reward">可能回报：{{ r.rewardDesc }}</div>
            <div class="realm-foot">
              <span v-if="r.contracted" class="realm-state st-done">✓ 已契约收服</span>
              <span v-else-if="r.cleared" class="realm-state st-ok">已破解</span>
              <span v-else-if="r.attempted" class="realm-state st-ing">探索中</span>
              <span v-else class="realm-state st-new">未探索</span>
              <button type="button" class="gx-btn gx-btn-primary gx-btn-sm" :disabled="busyId === r.code" @click="enterRealm(r)">
                {{ busyId === r.code ? '进入中…' : (r.attempted ? '继续探索' : '进入探索') }}
              </button>
            </div>
          </div>
        </div>
      </section>

      <!-- ============ 分区二：鬼当铺 ============ -->
      <section v-else-if="activeZone === 'pawn'" class="zone-section">
        <div class="zone-intro zi-pawn">
          <b>中立特殊鬼域 · 鬼当铺</b>
          <span>诡异无法消灭，交易只有生死博弈，不存在善意。你所求的线索、契机、灵异物品，对应的任务难度与代价同其价值对等。</span>
        </div>

        <!-- 所求清单 -->
        <section class="gx-panel pawn-wishes">
          <div class="gx-panel-title">提出你所求 <span class="gx-sub">价值越高，任务越难，代价越重</span></div>
          <div class="wish-grid">
            <div v-for="w in data.wishes" :key="w.code"
                 class="wish-card" :class="'wv-' + w.valueLevel" @click="openWish(w)">
              <div class="wish-top">
                <span class="wish-icon">{{ w.icon }}</span>
                <span class="wish-cat">{{ w.category }}</span>
                <span class="wish-value" :class="'wv-' + w.valueLevel">{{ w.valueLevel }}</span>
              </div>
              <h4>{{ w.name }}</h4>
              <p class="wish-desc">{{ w.description }}</p>
              <div class="wish-task-line">对等任务 · <b>{{ w.taskTitle }}</b> <span class="gx-badge gx-risk" :class="'gx-risk-' + w.taskRisk">{{ w.taskRisk }}</span></div>
              <div class="wish-effect" v-if="w.effectDesc"><b>真实效用</b>{{ w.effectDesc }}</div>
              <div class="wish-cost">代价 {{ w.coinCost }} 诡币 · 侵蚀 +{{ w.erosionCost }}% · 违约 +{{ w.defaultErosion }}%</div>
            </div>
          </div>
        </section>

        <!-- 我的交易 -->
        <section class="gx-panel">
          <div class="gx-panel-title">我的交易 <span class="gx-sub">{{ data.trades?.length || 0 }} 笔 · 生死自负</span></div>
          <p v-if="!data.trades?.length" class="gx-empty">尚未与鬼当铺交易。选择上方所求之物，接下它开出的任务。</p>
          <ul v-else class="trade-list">
            <li v-for="t in data.trades" :key="t.id" class="trade-row" :class="'ts-' + t.status">
              <span class="trade-icon">{{ t.icon }}</span>
              <div class="trade-info">
                <strong>{{ t.wishName }} <small>· {{ t.valueLevel }}价值</small></strong>
                <span class="trade-task">任务「{{ t.taskTitle }}」· 难度 {{ t.taskRisk }} · {{ t.taskDesc }}</span>
              </div>
              <span class="trade-status" :class="'ts-' + t.status">{{ t.status }}</span>
              <div class="trade-actions" v-if="t.status === '待履约'">
                <button type="button" class="gx-btn gx-btn-sm gx-btn-primary" :disabled="busyId === 't' + t.id" @click="settle(t, true)">
                  {{ busyId === 't' + t.id ? '结算中…' : '完成履约' }}
                </button>
                <button type="button" class="gx-btn gx-btn-sm gx-btn-danger" :disabled="busyId === 't' + t.id" @click="settle(t, false)">违约</button>
              </div>
              <span v-else class="trade-done">侵蚀 {{ t.status === '已完成' ? '+' + t.erosionCost : '+' + t.defaultErosion }}%</span>
            </li>
          </ul>
        </section>
      </section>

      <!-- ============ 分区三：禁忌高危鬼域 ============ -->
      <section v-else class="zone-section">
        <div class="zone-intro zi-taboo">
          <b>禁忌高危鬼域</b>
          <span>不建议进入。游荡高危本源诡异，杀人规则致命，失败将被永远留在里面 —— 但回报也最为丰厚。</span>
        </div>
        <div class="gx-grid">
          <div v-for="r in data.taboo" :key="r.code" class="gx-card realm-card rc-taboo">
            <div class="taboo-mark">禁</div>
            <div class="realm-head">
              <span class="realm-icon">{{ r.icon }}</span>
              <div class="realm-title">
                <h3>{{ r.name }}</h3>
                <span class="realm-meta">{{ r.code }} · {{ r.location }}</span>
              </div>
              <span class="gx-badge gx-risk" :class="riskClass(r.riskLevel)">{{ r.riskLevel }}</span>
            </div>
            <p class="realm-ghost"><span>游荡</span>{{ r.ghostDesc }}（{{ r.ghostCount }}）</p>
            <p class="realm-intro">{{ r.intro }}</p>
            <div class="realm-rule"><span>杀人规则</span>{{ r.ruleHint }}</div>
            <div class="realm-contract"><span>契约收服</span>{{ r.contractHint }}</div>
            <div class="realm-reward hi">{{ r.rewardDesc }}</div>
            <div class="realm-foot">
              <span v-if="r.contracted" class="realm-state st-done">✓ 已契约收服</span>
              <span v-else-if="r.cleared" class="realm-state st-ok">已攻克</span>
              <span v-else class="realm-state st-danger">高危未入</span>
              <button type="button" class="gx-btn gx-btn-sm gx-btn-danger" :disabled="busyId === r.code" @click="askEnterTaboo(r)">
                {{ busyId === r.code ? '进入中…' : (r.attempted ? '继续探索' : '冒险进入') }}
              </button>
            </div>
          </div>
        </div>
      </section>
    </template>

    <!-- 所求详情 / 达成交易 -->
    <div v-if="wishTarget" class="gx-overlay" @click.self="wishTarget = null">
      <div class="gx-modal wish-modal">
        <button class="gx-modal-close" @click="wishTarget = null">×</button>
        <div class="wish-modal-head">
          <span class="wish-icon">{{ wishTarget.icon }}</span>
          <div>
            <h3>向鬼当铺求取「{{ wishTarget.name }}」</h3>
            <span class="wish-value" :class="'wv-' + wishTarget.valueLevel">价值 {{ wishTarget.valueLevel }}</span>
          </div>
        </div>
        <p class="wish-modal-desc">{{ wishTarget.description }}</p>
        <div class="deal-box">
          <div class="deal-label">鬼当铺开出的对等任务</div>
          <div class="deal-task"><b>{{ wishTarget.taskTitle }}</b> <span class="gx-badge gx-risk" :class="'gx-risk-' + wishTarget.taskRisk">{{ wishTarget.taskRisk }}</span></div>
          <p class="deal-desc">{{ wishTarget.taskDesc }}</p>
          <dl class="gx-desc deal-terms">
            <dt>交易定金</dt><dd>{{ wishTarget.coinCost }} 诡币（违约不退）</dd>
            <dt>完成代价</dt><dd>侵蚀 +{{ wishTarget.erosionCost }}%</dd>
            <dt>违约反噬</dt><dd class="bad">侵蚀 +{{ wishTarget.defaultErosion }}%</dd>
            <dt>交易所得</dt><dd>{{ wishTarget.reward }}</dd>
            <dt class="effect-label">真实效用</dt><dd class="effect-value">{{ wishTarget.effectDesc }}</dd>
          </dl>
        </div>
        <p class="deal-warn">诡异无法消灭，这里没有善意。代价与你所求之物等值——价值越高，越是生死博弈。</p>
        <div class="gx-modal-actions">
          <button type="button" class="gx-btn" @click="wishTarget = null">放弃所求</button>
          <button type="button" class="gx-btn gx-btn-primary" :disabled="busyId === 'request'" @click="doRequest">
            {{ busyId === 'request' ? '立约中…' : '接受任务 · 达成交易' }}
          </button>
        </div>
      </div>
    </div>

    <!-- 禁忌鬼域进入确认 -->
    <div v-if="tabooTarget" class="gx-overlay" @click.self="tabooTarget = null">
      <div class="gx-modal confirm-modal">
        <button class="gx-modal-close" @click="tabooTarget = null">×</button>
        <h3>确认进入禁忌鬼域</h3>
        <p class="confirm-text">你正准备进入「{{ tabooTarget.name }}」。</p>
        <p class="taboo-warn">这里游荡着高危本源诡异，失败将被永远留在里面。诡异无法被消灭，收容等级 {{ tabooTarget.riskLevel }}。请确认你已备好意识锚点与退路。</p>
        <div class="gx-modal-actions">
          <button type="button" class="gx-btn" @click="tabooTarget = null">退回去</button>
          <button type="button" class="gx-btn gx-btn-danger" :disabled="busyId === tabooTarget.code" @click="confirmTaboo">仍然进入</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, inject, onMounted, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import {
  gxRealms, gxPawnRequest, gxPawnSettle,
  gxAcceptCommission, gxDomainEnter
} from '../api/gx'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()
const enterDomain = inject('enterDomain', () => {})

const zones = [
  { key: 'explore', label: '可探索鬼域', icon: '🔍' },
  { key: 'pawn', label: '鬼当铺', icon: '🏮' },
  { key: 'taboo', label: '禁忌高危', icon: '⛔' }
]
const activeZone = ref('explore')
const data = ref({ explore: [], pawn: [], taboo: [], wishes: [], trades: [], ongoingCommissionIds: [], coins: 0, erosion: 0 })
const loading = ref(true)
const error = ref('')
const busyId = ref(null)
const wishTarget = ref(null)
const tabooTarget = ref(null)

const erosionLevel = computed(() => (data.value.erosion || 0) >= 70 ? 'high' : (data.value.erosion || 0) >= 45 ? 'mid' : 'low')

function countOf(key) { return (data.value[key] || []).length }
/** 危险等级 → CSS class，A+ 含 + 号需映射为合法类名 Ap */
function riskClass(level) { return 'gx-risk-' + String(level || '').replace('+', 'p') }

async function load() {
  loading.value = true
  error.value = ''
  try { data.value = await gxRealms(props.username) }
  catch (e) { error.value = e.message }
  finally { loading.value = false }
}

/** 进入鬼域：若委托未接取则先接取，再进入副本 */
async function doEnter(r) {
  busyId.value = r.code
  try {
    if (r.commissionId && !(data.value.ongoingCommissionIds || []).includes(r.commissionId)) {
      await gxAcceptCommission(props.username, r.commissionId)
    }
    if (!r.commissionId) { showToast('该鬼域暂未开放探索'); return }
    const res = await gxDomainEnter(props.username, r.commissionId)
    const id = res.instance && res.instance.id
    showToast('已进入「' + r.name + '」，谨慎探索')
    if (id) enterDomain(id)
    else await load()
  } catch (e) { showToast(e.message) } finally { busyId.value = null }
}
function enterRealm(r) { doEnter(r) }
function askEnterTaboo(r) { tabooTarget.value = r }
function confirmTaboo() {
  const r = tabooTarget.value
  tabooTarget.value = null
  doEnter(r)
}

function openWish(w) { wishTarget.value = w }
async function doRequest() {
  if (busyId.value) return
  busyId.value = 'request'
  try {
    const w = wishTarget.value
    const res = await gxPawnRequest(props.username, w.code)
    showToast('交易达成：接下任务「' + w.taskTitle + '」，定金 ' + w.coinCost + ' 诡币')
    wishTarget.value = null
    await load()
  } catch (e) { showToast(e.message) } finally { busyId.value = null }
}

async function settle(t, complete) {
  busyId.value = 't' + t.id
  try {
    const res = await gxPawnSettle(props.username, t.id, complete)
    showToast(complete
      ? '履约完成 · 取得所求 · ' + res.detail
      : '违约反噬 · 侵蚀 +' + res.erosionDelta + '%')
    await load()
  } catch (e) { showToast(e.message) } finally { busyId.value = null }
}

onMounted(load)
</script>

<style scoped>
.explore-page { background: linear-gradient(180deg, #15171a 0%, #121416 100%); min-height: calc(100vh - 48px); }
/* 鬼当铺"特"级徽标 */
.gx-risk-特 { background: rgba(182,162,94,.1); color: var(--risk-c); border-color: rgba(182,162,94,.38); }
/* A+ 级（鬼公交）：介于 A 与 S 之间 */
.gx-risk-Ap { background: rgba(150,58,66,.15); color: #c26b74; border-color: rgba(150,58,66,.6); }

/* 三分区标签 */
.zone-tabs { display: flex; gap: 8px; margin: 16px 0 20px; flex-wrap: wrap; }
.zone-tab {
  display: inline-flex; align-items: center; gap: 9px;
  padding: 9px 16px; border: 1px solid var(--border); border-radius: 2px;
  background: transparent; color: var(--text-dim); font-family: inherit;
  font-size: 13px; letter-spacing: 1px; cursor: pointer;
  transition: color .25s ease, border-color .25s ease, background .25s ease;
}
.zone-tab:hover { color: var(--text-soft); }
.zone-tab .zt-icon { font-size: 15px; }
.zone-tab .zt-count { font-size: 10px; padding: 1px 6px; border: 1px solid var(--border); border-radius: 8px; opacity: .75; }
.zone-tab.on { background: rgba(255,255,255,.05); color: var(--text); border-color: var(--border-strong); }
.zone-tab.on.zt-explore { color: var(--success); border-color: rgba(111,143,121,.6); }
.zone-tab.on.zt-pawn { color: var(--risk-c); border-color: rgba(182,162,94,.6); }
.zone-tab.on.zt-taboo { color: var(--blood-soft); border-color: rgba(143,53,64,.75); }

/* 分区导语 */
.zone-intro {
  display: flex; flex-direction: column; gap: 6px;
  padding: 13px 16px; margin-bottom: 16px; border-left: 2px solid var(--border-strong);
  background: rgba(255,255,255,.02);
}
.zone-intro b { font-size: 13px; letter-spacing: 1px; }
.zone-intro span { font-size: 11px; color: var(--text-dim); line-height: 1.7; }
.zi-explore { border-left-color: var(--success); }
.zi-explore b { color: var(--success); }
.zi-pawn { border-left-color: var(--risk-c); }
.zi-pawn b { color: var(--risk-c); }
.zi-taboo { border-left-color: var(--blood); }
.zi-taboo b { color: var(--blood-soft); }

/* 鬼域卡片 */
.realm-card { display: flex; flex-direction: column; padding-top: 15px; position: relative; }
.rc-explore::before {
  content: ""; position: absolute; top: 0; left: 0; right: 0; height: 2px;
  background: linear-gradient(90deg, transparent, rgba(111,143,121,.55), transparent);
}
.rc-taboo {
  border-color: rgba(143,53,64,.45);
  background: linear-gradient(180deg, rgba(143,53,64,.06), rgba(255,255,255,.012));
}
.rc-taboo::before {
  content: ""; position: absolute; top: 0; left: 0; right: 0; height: 2px;
  background: linear-gradient(90deg, transparent, rgba(192,69,82,.7), transparent);
}
.taboo-mark {
  position: absolute; top: 12px; right: 12px; font-size: 34px; font-weight: 700;
  color: rgba(192,69,82,.13); line-height: 1; pointer-events: none;
}
.realm-head { display: flex; align-items: center; gap: 9px; padding-bottom: 11px; border-bottom: 1px solid var(--border); }
.realm-icon { font-size: 20px; flex-shrink: 0; }
.realm-title { display: flex; flex-direction: column; gap: 3px; flex: 1; }
.realm-title h3 { font-size: 13px; color: var(--text); font-weight: 600; }
.realm-meta { font-size: 10px; color: var(--text-dim); }
.realm-ghost { margin-top: 11px; font-size: 11px; color: var(--text-soft); line-height: 1.5; }
.realm-ghost span, .realm-rule span, .realm-contract span {
  display: inline-block; margin-right: 7px; padding: 1px 6px; font-size: 9px; letter-spacing: 1px;
  color: var(--text-dim); border: 1px solid var(--border); border-radius: 2px;
}
.realm-intro { margin-top: 9px; font-size: 11px; color: var(--text-dim); line-height: 1.65; }
.realm-rule { margin-top: 10px; font-size: 11px; color: var(--blood-soft); line-height: 1.6; }
.realm-contract { margin-top: 8px; font-size: 11px; color: var(--text-soft); line-height: 1.6; }
.realm-reward { margin-top: 11px; padding-top: 9px; border-top: 1px solid var(--border); font-size: 11px; color: var(--text-dim); }
.realm-reward.hi { color: var(--risk-b); }
.realm-foot { display: flex; align-items: center; justify-content: space-between; gap: 8px; margin-top: 12px; flex-wrap: wrap; }
.realm-state { font-size: 10px; padding: 2px 7px; border: 1px solid var(--border); border-radius: 2px; }
.st-new { color: var(--text-dim); }
.st-ing { color: var(--risk-c); border-color: rgba(182,162,94,.45); }
.st-ok { color: var(--success); border-color: rgba(111,143,121,.5); }
.st-done { color: var(--success); border-color: rgba(111,143,121,.6); }
.st-danger { color: var(--blood-soft); border-color: rgba(143,53,64,.55); }

/* 鬼当铺所求清单 */
.pawn-wishes { border-left: 2px solid var(--risk-c); }
.wish-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 9px; }
.wish-card {
  padding: 12px; border: 1px solid var(--border); border-radius: 2px;
  background: rgba(255,255,255,.018); cursor: pointer;
  transition: border-color .25s ease, background .25s ease, transform .18s ease;
}
.wish-card:hover { border-color: var(--border-strong); background: rgba(255,255,255,.035); transform: translateY(-1px); }
.wish-top { display: flex; align-items: center; gap: 8px; }
.wish-icon { font-size: 18px; }
.wish-cat { font-size: 9px; letter-spacing: 1px; color: var(--text-dim); border: 1px solid var(--border); padding: 1px 6px; border-radius: 2px; }
.wish-value { margin-left: auto; font-size: 9px; padding: 1px 7px; border-radius: 2px; }
.wish-value.wv-低 { color: var(--risk-d); border: 1px solid rgba(127,156,134,.5); }
.wish-value.wv-中 { color: var(--risk-c); border: 1px solid rgba(182,162,94,.5); }
.wish-value.wv-高 { color: var(--risk-a); border: 1px solid rgba(162,74,79,.55); }
.wish-value.wv-极高 { color: var(--blood-soft); border: 1px solid rgba(143,53,64,.7); }
.wish-card h4 { margin-top: 9px; font-size: 13px; color: var(--text); font-weight: 600; }
.wish-desc { margin-top: 5px; font-size: 11px; color: var(--text-dim); line-height: 1.6; }
.wish-task-line { margin-top: 9px; font-size: 11px; color: var(--text-soft); }
.wish-task-line b { color: var(--text); }
.wish-cost { margin-top: 7px; font-size: 10px; color: var(--blood-soft); }
.wish-effect { margin-top: 9px; padding: 7px 8px; border-left: 2px solid var(--success); background: rgba(111,143,121,.06); font-size: 10px; line-height: 1.65; color: var(--text-soft); }
.wish-effect b { color: var(--success); margin-right: 7px; font-weight: 600; }

/* 交易记录 */
.trade-list { list-style: none; display: flex; flex-direction: column; }
.trade-row { display: flex; align-items: center; gap: 12px; padding: 11px 4px; border-bottom: 1px solid var(--border); flex-wrap: wrap; }
.trade-row:last-child { border-bottom: none; }
.trade-icon { font-size: 18px; flex-shrink: 0; }
.trade-info { flex: 1; display: flex; flex-direction: column; gap: 4px; min-width: 180px; }
.trade-info strong { font-size: 12px; color: var(--text); font-weight: 500; }
.trade-info strong small { font-size: 10px; color: var(--text-dim); font-weight: 400; }
.trade-task { font-size: 10px; color: var(--text-dim); line-height: 1.5; }
.trade-status { font-size: 10px; padding: 2px 8px; border: 1px solid var(--border); border-radius: 2px; flex-shrink: 0; }
.trade-status.ts-待履约 { color: var(--risk-c); border-color: rgba(182,162,94,.5); }
.trade-status.ts-已完成 { color: var(--success); border-color: rgba(111,143,121,.5); }
.trade-status.ts-已违约 { color: var(--blood-soft); border-color: rgba(143,53,64,.6); }
.trade-actions { display: flex; gap: 6px; flex-shrink: 0; }
.trade-done { font-size: 10px; color: var(--text-dim); flex-shrink: 0; }

/* 所求弹层 */
.wish-modal-head { display: flex; align-items: center; gap: 12px; }
.wish-modal-head .wish-icon { font-size: 26px; }
.wish-modal-head h3 { font-size: 14px; color: var(--text); margin-bottom: 5px; }
.wish-modal-desc { margin-top: 14px; font-size: 12px; color: var(--text-soft); line-height: 1.7; }
.deal-box { margin-top: 14px; padding: 12px 14px; border: 1px solid var(--border); background: rgba(255,255,255,.02); }
.deal-label { font-size: 10px; letter-spacing: 1px; color: var(--text-dim); }
.deal-task { margin-top: 7px; display: flex; align-items: center; gap: 8px; }
.deal-task b { font-size: 13px; color: var(--text); }
.deal-desc { margin-top: 8px; font-size: 11px; color: var(--text-soft); line-height: 1.65; }
.deal-terms { margin-top: 12px; }
.deal-terms dd.bad { color: var(--blood-soft); }
.deal-terms dt.effect-label { color: var(--success); }
.deal-terms dd.effect-value { color: var(--text-soft); line-height: 1.7; }
.deal-warn { margin-top: 13px; font-size: 11px; color: var(--blood-soft); line-height: 1.7; padding-left: 9px; border-left: 2px solid var(--blood); }
.taboo-warn { margin-top: 12px; padding: 10px 12px; border-left: 2px solid var(--blood); background: rgba(143,53,64,.07); color: var(--blood-soft); font-size: 12px; line-height: 1.7; }
.confirm-text { color: var(--text-soft); font-size: 12px; }

@media (max-width: 780px) {
  .wish-grid { grid-template-columns: 1fr; }
  .zone-tab { padding: 7px 11px; font-size: 12px; }
}
</style>
