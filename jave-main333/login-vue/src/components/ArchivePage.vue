<template>
  <div class="gx-page archive-page">
    <SectNav active="archive" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>档案</h1>
        <p>诡异图鉴 / 线索笔记 / 事件卷宗 —— 每一条线索都可能是活下来的钥匙</p>
      </div>
      <div class="gx-hero-actions">
        <button type="button" class="gx-btn" @click="openNewNote">＋ 新增笔记</button>
      </div>
    </header>

    <div class="source-notice">
      <b>档案可信度警示</b>
      <span>官方卷宗可能存在错误记录；个人笔记来自亲历判断。任何单一来源都不应被完全信任，请交叉核对。</span>
    </div>

    <!-- 三分栏：简约标签 -->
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

    <section class="gx-panel">
      <div class="gx-panel-title">{{ currentTabLabel }} <span class="gx-sub">共 {{ list.length }} 份</span></div>
      <p v-if="error" class="gx-empty">{{ error }}</p>
      <p v-else-if="!loading && !list.length" class="gx-empty">此分栏暂无档案</p>
      <Transition name="page-turn" mode="out-in">
        <div :key="activeTab + flag" class="gx-grid">
          <div
            v-for="item in list"
            :key="item.id"
            class="gx-card archive-card"
            :class="{ starred: item.starred === 1, 'own-note': item.owner === username && item.category === '笔记' }"
          >
            <div class="archive-head">
              <h3>{{ item.title }}</h3>
              <div class="archive-badges">
                <span class="gx-badge gx-risk" :class="'gx-risk-' + item.riskLevel">{{ item.riskLevel }}</span>
                <span class="gx-badge" :class="isPersonal(item) ? 'source-personal' : 'source-official'">{{ isPersonal(item) ? '个人记录' : '官方归档' }}</span>
                <span class="gx-badge gx-tag-plain">{{ item.code }}</span>
              </div>
            </div>
            <p class="archive-summary" :class="{ 'gx-handwriting': item.owner === username && item.category === '笔记' }">{{ item.summary }}</p>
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

    <!-- 详情弹层 -->
    <div v-if="detail" class="gx-overlay" @click.self="detail = null">
      <div class="gx-modal">
        <button class="gx-modal-close" @click="detail = null">×</button>
        <h3>{{ detail.title }}</h3>
        <div class="detail-badges">
          <span class="gx-badge gx-risk" :class="'gx-risk-' + detail.riskLevel">危险 {{ detail.riskLevel }}</span>
          <span class="gx-badge gx-tag-plain">{{ detail.code }}</span>
          <span class="gx-badge gx-tag">{{ detail.category }}</span>
          <span class="gx-badge" :class="isPersonal(detail) ? 'source-personal' : 'source-official'">{{ isPersonal(detail) ? '个人记录 · 待交叉验证' : '官方归档 · 仍须核对' }}</span>
          <span v-if="detail.owner === username" class="gx-badge gx-tag">我的笔记</span>
        </div>
        <p style="margin:14px 0;color:var(--text-soft)">{{ detail.summary }}</p>
        <div class="gx-content" :class="{ 'gx-handwriting': detail.owner === username && detail.category === '笔记' }">{{ detail.content || '（暂无详细记录）' }}</div>
        <div class="gx-modal-actions">
          <button type="button" class="gx-btn" @click="detail = null">关闭</button>
        </div>
      </div>
    </div>

    <!-- 新增笔记弹层 -->
    <div v-if="showNew" class="gx-overlay" @click.self="showNew = false">
      <div class="gx-modal">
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
  { key: '笔记', label: '线索笔记' },
  { key: '案件', label: '事件卷宗' }
]
const activeTab = ref('诡异')
const flag = ref('')
const list = ref([])
const detail = ref(null)
const showNew = ref(false)
const saving = ref(false)
const loading = ref(false)
const error = ref('')
const newForm = reactive({ title: '', content: '', tags: '', riskLevel: 'D' })

const currentTabLabel = computed(() => tabs.find(t => t.key === activeTab.value)?.label || '档案')

function tagList(tags) { return tags ? tags.split(',').map(t => t.trim()).filter(Boolean) : [] }
function isPersonal(item) { return !!item && item.owner === props.username && item.category === '笔记' }

async function load() {
  loading.value = true
  error.value = ''
  try {
    const data = await gxArchives({ username: props.username, category: activeTab.value, flag: flag.value })
    list.value = data.list || []
  } catch (e) { error.value = e.message } finally { loading.value = false }
}
function switchTab(k) { activeTab.value = k; load() }
function switchFlag(f) { flag.value = f; load() }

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
    await load()
  } catch (e) { showToast(e.message) } finally { saving.value = false }
}

onMounted(load)
</script>

<style scoped>
/* 冷灰褐卷宗底色 */
.archive-page { background: linear-gradient(180deg, #25231e 0%, #201f1b 100%); min-height: calc(100vh - 48px); }
.archive-page .gx-panel { background: rgba(44, 41, 35, .55); border-color: var(--paper-line); }
.archive-page .gx-card { background: rgba(46, 43, 37, .5); border-color: var(--paper-line); }
.archive-page .gx-card:hover { background: rgba(56, 52, 44, .6); border-color: rgba(196,184,160,.3); }
.archive-page .gx-panel-title, .archive-page h3 { color: var(--paper-text); }
.archive-page .gx-badge.gx-tag-plain { border-color: var(--paper-line); color: #a9a293; }
.archive-page .gx-input, .archive-page .gx-textarea, .archive-page .gx-select { background: rgba(20,19,16,.55); border-color: var(--paper-line); color: var(--paper-text); }

.source-notice { display: flex; gap: 12px; align-items: center; margin: 14px 0 0; padding: 10px 13px; border: 1px solid rgba(143,53,64,.35); border-left: 2px solid var(--blood); background: rgba(143,53,64,.06); font-size: 11px; line-height: 1.7; }
.source-notice b { flex-shrink: 0; color: var(--blood-soft); font-weight: 500; letter-spacing: 1px; }
.source-notice span { color: var(--text-dim); }
.source-official { color: var(--cool-soft); border-color: rgba(91,132,150,.4); background: rgba(91,132,150,.06); }
.source-personal { color: var(--risk-c); border-color: rgba(182,162,94,.4); background: rgba(182,162,94,.06); }

/* 简约分栏标签 */
.archive-tabs { display: flex; gap: 0; margin: 16px 0 0; border-bottom: 1px solid var(--paper-line); }
.archive-tab {
  padding: 9px 18px; border: none; border-bottom: 2px solid transparent;
  background: transparent; color: var(--text-dim); font-family: inherit; font-size: 13px;
  letter-spacing: 1px; cursor: pointer; transition: color .25s ease, border-color .25s ease;
}
.archive-tab:hover { color: var(--paper-text); }
.archive-tab.active { color: var(--paper-text); border-bottom-color: var(--blood-soft); }
.archive-flags { display: flex; gap: 7px; margin: 12px 0 14px; }
.archive-flag {
  padding: 3px 10px; border: 1px solid var(--paper-line); border-radius: 2px;
  background: transparent; color: var(--text-dim); font-family: inherit; font-size: 11px;
  cursor: pointer; transition: color .25s ease, border-color .25s ease;
}
.archive-flag:hover { color: var(--paper-text); }
.archive-flag.active { color: var(--paper-text); border-color: rgba(196,184,160,.4); background: rgba(196,184,160,.06); }

/* 卡片：重点用暗红左边线 */
.archive-card { display: flex; flex-direction: column; }
.archive-card.starred { border-left: 2px solid var(--blood-soft); }
.archive-head h3 { font-size: 13px; margin-bottom: 8px; font-weight: 600; }
.archive-badges { display: flex; gap: 6px; flex-wrap: wrap; }
.archive-summary { color: #a9a293; font-size: 12px; line-height: 1.65; margin-top: 11px; flex: 1; }
.archive-card.own-note .gx-card, .own-note { background: rgba(52,46,38,.55); }
.archive-tags { display: flex; gap: 6px; flex-wrap: wrap; margin-top: 8px; }
.archive-actions { display: flex; gap: 7px; margin-top: 13px; flex-wrap: wrap; }
.detail-badges { display: flex; gap: 8px; flex-wrap: wrap; }

/* 淡翻纸过渡：慢、克制、无花特效 */
.page-turn-enter-active, .page-turn-leave-active { transition: opacity .3s ease, transform .3s ease; }
.page-turn-enter-from { opacity: 0; transform: translateX(6px); }
.page-turn-leave-to { opacity: 0; transform: translateX(-6px); }
</style>
