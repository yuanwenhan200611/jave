<template>
  <div class="gx-page archive-page">
    <SectNav active="archive" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>档案</h1>
        <p>诡异图鉴 / 诡物志 / 线索笔记 / 事件卷宗 —— 每一条线索都可能是活下来的钥匙</p>
      </div>
      <div class="gx-hero-actions">
        <button type="button" class="gx-btn" @click="openNewNote">＋ 新增笔记</button>
      </div>
    </header>

    <div class="source-notice">
      <b>档案可信度警示</b>
      <span>官方卷宗可能存在错误记录；个人笔记来自亲历判断。任何单一来源都不应被完全信任，请交叉核对后再据此行动。</span>
    </div>

    <!-- 危险等级速查：实用设定，点开即知该怎么应对 -->
    <details class="risk-guide">
      <summary>危险等级速查 · 遭遇时如何处置</summary>
      <div class="risk-guide-body">
        <div v-for="g in riskGuide" :key="g.level" class="risk-guide-item">
          <b :class="'rk-' + g.level">{{ g.level }}</b>
          <span><i>{{ g.name }}</i> — {{ g.desc }}</span>
        </div>
      </div>
    </details>

    <!-- 四分栏 -->
    <div class="archive-tabs">
      <button
        v-for="tab in tabs"
        :key="tab.key"
        type="button"
        class="archive-tab"
        :class="{ active: activeTab === tab.key }"
        @click="switchTab(tab.key)"
      >{{ tab.label }}</button>
    </div>

    <div class="archive-flags">
      <button type="button" class="archive-flag" :class="{ active: flag === '' }" @click="switchFlag('')">全部</button>
      <button type="button" class="archive-flag" :class="{ active: flag === 'starred' }" @click="switchFlag('starred')">重点</button>
      <button type="button" class="archive-flag" :class="{ active: flag === 'archived' }" @click="switchFlag('archived')">归档</button>
    </div>

    <!-- 危险等级筛选，带数量角标 -->
    <div class="risk-filter">
      <span class="risk-filter-label">危险等级</span>
      <button
        v-for="r in ['D','C','B','A','S']"
        :key="r"
        type="button"
        class="risk-chip"
        :class="['rk-' + r, { active: riskFilter === r }]"
        @click="riskFilter = riskFilter === r ? '' : r"
      >{{ r }} <small>{{ riskCount(r) }}</small></button>
      <button type="button" class="risk-chip clear" :class="{ active: !riskFilter }" @click="riskFilter = ''">不限</button>
    </div>

    <section class="gx-panel">
      <div class="gx-panel-title">
        {{ currentTabLabel }}
        <span class="gx-sub">共 {{ filteredList.length }} 份<template v-if="starCount"> · 重点 {{ starCount }}</template></span>
      </div>
      <p v-if="error" class="gx-empty">{{ error }}</p>
      <p v-else-if="!loading && !filteredList.length" class="gx-empty">此分栏暂无符合筛选条件的档案</p>
      <Transition name="page-turn" mode="out-in">
        <div :key="activeTab + flag + riskFilter" class="gx-grid">
          <div
            v-for="item in filteredList"
            :key="item.id"
            class="gx-card archive-card paper-frame paper-frame--torn"
            :class="{ starred: item.starred === 1, 'own-note': isPersonal(item) }"
          >
            <span class="archive-watermark" aria-hidden="true">{{ watermark(item) }}</span>
            <div class="archive-head">
              <h3>{{ item.title }}</h3>
              <div class="archive-badges">
                <span class="gx-badge gx-risk" :class="'gx-risk-' + item.riskLevel">{{ item.riskLevel }}</span>
                <span class="gx-badge" :class="isPersonal(item) ? 'source-personal' : 'source-official'">{{ isPersonal(item) ? '个人记录' : '官方归档' }}</span>
                <span class="gx-badge gx-tag-plain">{{ item.code }}</span>
              </div>
            </div>
            <p class="archive-summary" :class="{ 'gx-handwriting': isPersonal(item) }">{{ item.summary }}</p>
            <div v-if="keyPoints(item).length" class="archive-key">
              <span v-for="(kp, i) in keyPoints(item)" :key="i" class="archive-key-line">
                <b>{{ kp.label }}</b>{{ kp.text }}
              </span>
            </div>
            <div class="archive-tags">
              <span v-for="t in tagList(item.tags)" :key="t" class="gx-badge gx-tag-plain">{{ t }}</span>
            </div>
            <div class="archive-actions">
              <button type="button" class="gx-btn gx-btn-sm" @click="openDetail(item)">查看详情</button>
              <button type="button" class="gx-btn gx-btn-sm" @click="toggleStar(item)">
                {{ item.starred === 1 ? '取消重点' : '标记重点' }}
              </button>
              <button v-if="item.owner === username" type="button" class="gx-btn gx-btn-sm" @click="toggleArchive(item)">
                {{ item.archived === 1 ? '取消归档' : '归档' }}
              </button>
            </div>
          </div>
        </div>
      </Transition>
    </section>

    <!-- 详情弹层：暖色遮罩 + 亮纸页 + 结构化要点 + 做旧印章 -->
    <div v-if="detail" class="gx-overlay gx-overlay--paper" @click.self="detail = null">
      <div class="gx-modal paper-frame paper-frame--clean">
        <button class="gx-modal-close" @click="detail = null">×</button>
        <span class="detail-stamp paper-stamp" :class="stampClass(detail)">{{ stampText(detail) }}</span>
        <h3>{{ detail.title }}</h3>
        <div class="detail-badges">
          <span class="gx-badge gx-risk" :class="'gx-risk-' + detail.riskLevel">危险 {{ detail.riskLevel }}</span>
          <span class="gx-badge gx-tag-plain">{{ detail.code }}</span>
          <span class="gx-badge gx-tag">{{ detail.category }}</span>
          <span class="gx-badge" :class="isPersonal(detail) ? 'source-personal' : 'source-official'">{{ isPersonal(detail) ? '个人记录 · 待交叉验证' : '官方归档 · 仍须核对' }}</span>
          <span v-if="detail.owner === username" class="gx-badge gx-tag">我的笔记</span>
        </div>
        <p class="archive-detail-summary">{{ detail.summary }}</p>

        <div v-if="sections(detail).length" class="detail-sections">
          <div v-for="(sec, i) in sections(detail)" :key="i" class="detail-row" :class="'is-' + sec.kind">
            <span class="detail-label">{{ sec.label }}</span>
            <span class="detail-text" :class="{ 'gx-handwriting': isPersonal(detail) }">{{ sec.text }}</span>
          </div>
        </div>
        <div v-else class="gx-content" :class="{ 'gx-handwriting': isPersonal(detail) }">{{ detail.content || '（暂无详细记录）' }}</div>

        <div class="gx-modal-actions">
          <button type="button" class="gx-btn" @click="detail = null">关闭</button>
        </div>
      </div>
    </div>

    <!-- 新增笔记弹层 -->
    <div v-if="showNew" class="gx-overlay gx-overlay--paper" @click.self="showNew = false">
      <div class="gx-modal paper-frame paper-frame--clean">
        <button class="gx-modal-close" @click="showNew = false">×</button>
        <h3>新增线索笔记</h3>
        <div class="gx-field">
          <label>笔记标题</label>
          <input v-model="newForm.title" class="gx-input" placeholder="例如：副本三楼的杀人规则">
        </div>
        <div class="gx-field">
          <label>危险等级</label>
          <select v-model="newForm.riskLevel" class="gx-select">
            <option v-for="r in ['D','C','B','A','S']" :key="r" :value="r">{{ r }} 级</option>
          </select>
        </div>
        <div class="gx-field">
          <label>标签（逗号分隔）</label>
          <input v-model="newForm.tags" class="gx-input" placeholder="规则,副本,回声">
        </div>
        <div class="gx-field">
          <label>笔记内容</label>
          <textarea v-model="newForm.content" class="gx-textarea" placeholder="记录你在副本里发现的规则与线索…"></textarea>
        </div>
        <div class="gx-modal-actions">
          <button type="button" class="gx-btn" @click="showNew = false">取消</button>
          <button type="button" class="gx-btn gx-btn-primary" :disabled="saving" @click="saveNote">{{ saving ? '保存中…' : '保存笔记' }}</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import { gxArchives, gxAddNote, gxMarkCodex, gxCodexDetail } from '../api/gx'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()

const tabs = [
  { key: '诡异', label: '诡异图鉴' },
  { key: '诡物', label: '诡物志' },
  { key: '笔记', label: '线索笔记' },
  { key: '案件', label: '事件卷宗' }
]
const riskGuide = [
  { level: 'D', name: '低危', desc: '可单人侦查，佩戴基础防护即可。' },
  { level: 'C', name: '中危', desc: '需两人同行，携带封印胶带，勿单独行动。' },
  { level: 'B', name: '高危', desc: '须向执事报备，配封印器具，保持撤离路线畅通。' },
  { level: 'A', name: '极危', desc: '非 A 级调查员禁止接近，发现即刻上报封锁。' },
  { level: 'S', name: '最高', desc: '绝对封存，禁止一切民间接触，仅最高权限可调阅。' }
]
const SEG_RE = /(规则|能力|代价|背景|结论|判定|笔记|封存|应对|备注|注意|线索)[：:]/
const KEY_LABELS = ['规则', '能力', '代价', '结论', '应对', '注意', '线索']
const RULE_LABELS = ['规则', '能力', '应对', '注意']

const activeTab = ref('诡异')
const flag = ref('')
const riskFilter = ref('')
const list = ref([])
const detail = ref(null)
const showNew = ref(false)
const saving = ref(false)
const loading = ref(false)
const error = ref('')
const newForm = reactive({ title: '', content: '', tags: '', riskLevel: 'D' })

const currentTabLabel = computed(() => tabs.find(t => t.key === activeTab.value)?.label || '档案')
const filteredList = computed(() => riskFilter.value ? list.value.filter(i => i.riskLevel === riskFilter.value) : list.value)
const starCount = computed(() => filteredList.value.filter(i => i.starred === 1).length)

function tagList(tags) { return tags ? tags.split(',').map(t => t.trim()).filter(Boolean) : [] }
function isPersonal(item) { return !!item && item.owner === props.username && item.category === '笔记' }
function riskCount(r) { return list.value.filter(i => i.riskLevel === r).length }

function kindOf(label) {
  if (RULE_LABELS.includes(label)) return 'rule'
  if (KEY_LABELS.includes(label)) return 'key'
  return 'info'
}
/** 把“规则：…代价：…”这类正文拆成可操作要点 */
function splitSections(content) {
  if (!content) return []
  const text = String(content).trim()
  const marked = text.replace(/(规则|能力|代价|背景|结论|判定|笔记|封存|应对|备注|注意|线索)[：:]/g, '\u0001$1\u0002')
  if (!marked.includes('\u0001')) return [{ label: '记录', text, kind: 'info' }]
  return marked.split('\u0001').filter(Boolean).map(seg => {
    const idx = seg.indexOf('\u0002')
    if (idx < 0) return { label: '', text: seg.trim(), kind: 'info' }
    const label = seg.slice(0, idx)
    return { label, text: seg.slice(idx + 1).trim(), kind: kindOf(label) }
  }).filter(s => s.text)
}
function sections(item) { return item ? splitSections(item.content) : [] }
function keyPoints(item) {
  return splitSections(item?.content).filter(s => s.kind === 'rule').slice(0, 2).map(s => ({
    label: s.label,
    text: s.text.length > 34 ? s.text.slice(0, 34) + '…' : s.text
  }))
}
function watermark(item) {
  if (item?.riskLevel === 'S') return '绝密'
  if (isPersonal(item)) return '待核'
  return '已归档'
}
function stampText(item) {
  if (isPersonal(item)) return '待交叉验证'
  if (item?.riskLevel === 'S') return '最高密级'
  return '官方归档'
}
function stampClass(item) {
  if (isPersonal(item)) return 'paper-stamp--check paper-stamp--faded'
  if (item?.riskLevel === 'S') return 'paper-stamp--seal'
  return 'paper-stamp--faded'
}

async function load() {
  loading.value = true
  error.value = ''
  try {
    const data = await gxArchives({ username: props.username, category: activeTab.value, flag: flag.value })
    list.value = data.list || []
  } catch (e) { error.value = e.message } finally { loading.value = false }
}
function switchTab(k) { activeTab.value = k; riskFilter.value = ''; load() }
function switchFlag(f) { flag.value = f; riskFilter.value = ''; load() }

async function openDetail(item) {
  try { detail.value = await gxCodexDetail(item.id) } catch (e) { showToast(e.message) }
}
async function toggleStar(item) {
  try {
    await gxMarkCodex(props.username, item.id, 'starred', item.starred === 1 ? 0 : 1)
    item.starred = item.starred === 1 ? 0 : 1
    showToast(item.starred === 1 ? '已标记为重点' : '已取消重点')
  } catch (e) { showToast(e.message) }
}
async function toggleArchive(item) {
  try {
    await gxMarkCodex(props.username, item.id, 'archived', item.archived === 1 ? 0 : 1)
    showToast(item.archived === 1 ? '已归档' : '已取消归档')
    if (flag.value) load()
  } catch (e) { showToast(e.message) }
}
function openNewNote() {
  newForm.title = ''
  newForm.content = ''
  newForm.tags = ''
  newForm.riskLevel = 'D'
  showNew.value = true
}
async function saveNote() {
  if (!newForm.title.trim()) { showToast('请输入笔记标题'); return }
  saving.value = true
  try {
    await gxAddNote({
      username: props.username,
      title: newForm.title,
      content: newForm.content,
      tags: newForm.tags,
      riskLevel: newForm.riskLevel
    })
    showToast('笔记已保存')
    showNew.value = false
    activeTab.value = '笔记'
    flag.value = ''
    riskFilter.value = ''
    await load()
  } catch (e) { showToast(e.message) } finally { saving.value = false }
}

onMounted(load)
</script>

<style scoped>
/* 页面底色：深色档案柜，衬托泛黄残页 */
.archive-page { background: linear-gradient(180deg, #26231d 0%, #1f1d18 100%); min-height: calc(100vh - 48px); }
.archive-page .gx-panel { background: rgba(44, 41, 35, .55); border-color: var(--paper-line); }
.archive-page .gx-panel-title { color: var(--paper-text); }
.archive-page .gx-badge.gx-tag-plain { border-color: rgba(92,72,42,.4); color: #5b4a31; }
.archive-page .gx-input, .archive-page .gx-textarea, .archive-page .gx-select { background: rgba(255,250,235,.32); border-color: rgba(92,72,42,.45); color: #332a1b; }

.source-notice { display: flex; gap: 12px; align-items: center; margin: 14px 0 0; padding: 10px 13px; border: 1px solid rgba(143,53,64,.35); border-left: 2px solid var(--blood); background: rgba(143,53,64,.06); font-size: 11px; line-height: 1.7; }
.source-notice b { flex-shrink: 0; color: var(--blood-soft); font-weight: 500; letter-spacing: 1px; }
.source-notice span { color: var(--text-dim); }
.source-official { color: #3f5a66; border-color: rgba(63,90,102,.45); background: rgba(91,132,150,.12); }
.source-personal { color: #7a6222; border-color: rgba(122,98,34,.45); background: rgba(182,162,94,.16); }

/* 危险等级速查 */
.risk-guide { margin: 14px 0 0; border: 1px solid rgba(196,184,160,.16); border-radius: 3px; background: rgba(44,41,35,.5); }
.risk-guide summary { list-style: none; cursor: pointer; padding: 9px 13px; font-size: 11px; color: var(--paper-text); letter-spacing: 1px; }
.risk-guide summary::-webkit-details-marker { display: none; }
.risk-guide summary::before { content: "▸ "; color: var(--blood-soft); }
.risk-guide[open] summary::before { content: "▾ "; }
.risk-guide-body { padding: 2px 13px 13px; display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 8px 16px; }
.risk-guide-item { display: flex; gap: 8px; align-items: baseline; font-size: 11px; line-height: 1.6; color: var(--text-dim); }
.risk-guide-item b { flex: 0 0 17px; text-align: center; border: 1px solid currentColor; border-radius: 2px; font-weight: 600; }
.risk-guide-item i { font-style: normal; color: var(--paper-text); }
.rk-D { color: #4c6b52; } .rk-C { color: #84661f; } .rk-B { color: #9c6531; } .rk-A { color: #a24a4f; } .rk-S { color: #b15660; }

/* 分栏标签 */
.archive-tabs { display: flex; gap: 0; margin: 16px 0 0; border-bottom: 1px solid var(--paper-line); }
.archive-tab { padding: 9px 18px; border: none; border-bottom: 2px solid transparent; background: transparent; color: var(--text-dim); font-family: inherit; font-size: 13px; letter-spacing: 1px; cursor: pointer; transition: color .25s ease, border-color .25s ease; }
.archive-tab:hover { color: var(--paper-text); }
.archive-tab.active { color: var(--paper-text); border-bottom-color: var(--blood-soft); }
.archive-flags { display: flex; gap: 7px; margin: 12px 0 4px; }
.archive-flag { padding: 3px 10px; border: 1px solid var(--paper-line); border-radius: 2px; background: transparent; color: var(--text-dim); font-family: inherit; font-size: 11px; cursor: pointer; transition: color .25s ease, border-color .25s ease; }
.archive-flag:hover { color: var(--paper-text); }
.archive-flag.active { color: var(--paper-text); border-color: rgba(196,184,160,.4); background: rgba(196,184,160,.06); }

/* 危险等级筛选 */
.risk-filter { display: flex; gap: 6px; align-items: center; flex-wrap: wrap; margin: 6px 0 14px; }
.risk-filter-label { font-size: 11px; color: var(--text-dim); letter-spacing: 1px; margin-right: 2px; }
.risk-chip { padding: 3px 9px; border: 1px solid var(--paper-line); border-radius: 2px; background: transparent; color: var(--text-dim); font-family: inherit; font-size: 11px; cursor: pointer; transition: color .25s ease, border-color .25s ease, background .25s ease; }
.risk-chip small { opacity: .65; margin-left: 2px; font-size: 10px; }
.risk-chip:hover { color: var(--paper-text); }
.risk-chip.active { color: var(--paper-text); border-color: rgba(196,184,160,.45); background: rgba(196,184,160,.08); }
.risk-chip.active.rk-S { color: var(--blood-soft); border-color: var(--blood); background: rgba(143,53,64,.12); }

/* 卡片 */
.archive-card { display: flex; flex-direction: column; overflow: hidden; }
.archive-card.starred { border-left: 3px solid #8f3540; }
.archive-watermark { position: absolute; right: 10px; bottom: 44px; z-index: -1; font-family: "STKaiti","KaiTi","楷体",serif; font-size: 46px; font-weight: 700; letter-spacing: 4px; color: #6b4a22; opacity: .12; transform: rotate(-14deg); pointer-events: none; user-select: none; line-height: 1; }
.archive-head h3 { font-size: 13px; margin-bottom: 8px; font-weight: 600; color: #332a1b; }
.archive-badges { display: flex; gap: 6px; flex-wrap: wrap; }
.archive-summary { color: #5c4c35; font-size: 12px; line-height: 1.65; margin-top: 11px; }
.archive-key { display: flex; flex-direction: column; gap: 4px; margin-top: 9px; padding: 7px 9px; border-left: 2px solid rgba(143,53,64,.5); background: rgba(143,53,64,.06); }
.archive-key-line { font-size: 11px; line-height: 1.55; color: #5c3f24; }
.archive-key-line b { color: #8f3540; margin-right: 6px; font-weight: 600; }
.archive-card.own-note { background-color: #d9c8a0; }
.archive-tags { display: flex; gap: 6px; flex-wrap: wrap; margin-top: 8px; }
.archive-actions { display: flex; gap: 7px; margin-top: 13px; flex-wrap: wrap; }

/* 详情弹层：结构化要点 */
.detail-badges { display: flex; gap: 8px; flex-wrap: wrap; }
.gx-modal.paper-frame h3 { padding-right: 130px; }
.archive-detail-summary { margin: 14px 0 4px; color: #5c4c35; }
.detail-stamp { position: absolute; top: 24px; right: 24px; }
.detail-sections { margin-top: 12px; }
.detail-row { display: flex; gap: 11px; padding: 9px 0; border-bottom: 1px dashed rgba(92,72,42,.28); }
.detail-row:last-child { border-bottom: none; }
.detail-label { flex: 0 0 auto; align-self: flex-start; padding: 1px 8px; border: 1px solid rgba(92,72,42,.5); border-radius: 2px; background: rgba(255,248,224,.4); color: #5b4a31; font-size: 11px; letter-spacing: 1px; white-space: nowrap; }
.detail-row.is-rule .detail-label { color: #8f3540; border-color: rgba(143,53,64,.6); background: rgba(143,53,64,.07); font-weight: 600; }
.detail-row.is-rule .detail-text { color: #402f18; font-weight: 500; }
.detail-text { color: #3f3523; font-size: 13px; line-height: 1.85; white-space: pre-wrap; }

/* 淡翻纸过渡 */
.page-turn-enter-active, .page-turn-leave-active { transition: opacity .3s ease, transform .3s ease; }
.page-turn-enter-from { opacity: 0; transform: translateX(6px); }
.page-turn-leave-to { opacity: 0; transform: translateX(-6px); }
</style>
