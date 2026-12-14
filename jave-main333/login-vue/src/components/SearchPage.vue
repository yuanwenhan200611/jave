<template>
  <div class="gx-page">
    <SectNav active="search" :username="username" @nav="k => emit('nav', k)" @logout="emit('logout')" />

    <header class="gx-hero">
      <div>
        <h1>检索</h1>
        <p>档案检索终端 —— 按代号、诡物名称或关键词调阅已归档记录</p>
      </div>
    </header>

    <!-- 搜索框：细边框长条，无多余装饰 -->
    <section class="gx-panel search-panel">
      <div class="search-bar">
        <input
          v-model="keyword"
          class="search-input"
          placeholder="输入诡异代号（GX-001）、诡物名称、案件或规则关键词…"
          @keyup.enter="doSearch"
        >
        <button type="button" class="gx-btn gx-btn-primary" :disabled="loading" @click="doSearch">
          {{ loading ? '检索中…' : '检索' }}
        </button>
      </div>

      <!-- 分类快捷标签：浅灰小字 -->
      <div class="gx-chips cat-chips">
        <button
          v-for="cat in categories"
          :key="cat"
          type="button"
          class="gx-chip"
          :class="{ active: activeCat === cat }"
          @click="switchCat(cat)"
        >{{ cat }} <small>{{ counts[cat] ?? 0 }}</small></button>
        <button type="button" class="gx-chip" :class="{ active: activeCat === '' }" @click="switchCat('')">全部</button>
      </div>

      <div class="sort-row">
        <span class="sort-label">排序</span>
        <button v-for="s in sorts" :key="s.v" type="button" class="sort-link" :class="{ on: sort === s.v }" @click="changeSort(s.v)">{{ s.t }}</button>
      </div>
    </section>

    <!-- 搜索结果：档案列表，一行一条 -->
    <section class="gx-panel">
      <div class="gx-panel-title">检索结果 <span class="gx-sub">共 {{ total }} 条</span></div>
      <p v-if="error" class="gx-empty">{{ error }}</p>
      <p v-else-if="!loading && !results.length" class="gx-empty">未检索到相关档案 —— 换个关键词或分类试试</p>
      <ul v-else class="result-list">
        <li v-for="item in results" :key="item.id" class="result-row" @click="openDetail(item)">
          <span class="result-code">{{ item.code }}</span>
          <div class="result-main">
            <div class="result-head">
              <strong>{{ item.title }}</strong>
              <span class="gx-badge gx-risk" :class="'gx-risk-' + item.riskLevel">{{ item.riskLevel }}</span>
              <span class="gx-badge gx-tag-plain">{{ item.category }}</span>
              <span v-if="item.starred" class="flag-star">重点</span>
            </div>
            <p class="result-summary">{{ item.summary }}</p>
          </div>
          <span class="result-meta">
            <span class="view-count">查阅 {{ item.viewCount || 0 }}</span>
            <span class="result-go">调阅 ›</span>
          </span>
        </li>
      </ul>
    </section>

    <!-- 历史搜索：折叠在底部，字体更淡 -->
    <details class="gx-fold history-fold">
      <summary>历史检索 <span class="fold-count">{{ history.length }}</span></summary>
      <div class="fold-body">
        <div class="history-toolbar" v-if="history.length">
          <button type="button" class="text-btn danger" @click="clearAll">清除全部</button>
        </div>
        <p v-if="!history.length" class="gx-empty">暂无检索记录</p>
        <div v-else class="history-list">
          <div v-for="h in history" :key="h.id" class="history-item" @click="reSearch(h)">
            <span class="history-kw">{{ h.keyword }}</span>
            <span class="history-meta">{{ h.category || '全部' }} · {{ h.resultCount }} 条 · {{ fmtTime(h.createTime) }}</span>
            <button type="button" class="history-del" title="删除此条" @click.stop="clearOne(h)">×</button>
          </div>
        </div>
      </div>
    </details>

    <!-- 档案详情弹层 -->
    <div v-if="detail" class="gx-overlay" @click.self="detail = null">
      <div class="gx-modal">
        <button class="gx-modal-close" @click="detail = null">×</button>
        <h3>{{ detail.title }}</h3>
        <div class="detail-head-badges">
          <span class="gx-badge gx-risk" :class="'gx-risk-' + detail.riskLevel">危险等级 {{ detail.riskLevel }}</span>
          <span class="gx-badge gx-tag-plain">{{ detail.code }}</span>
          <span class="gx-badge gx-tag">{{ detail.category }}</span>
        </div>
        <p style="margin:14px 0;color:var(--text-soft)">{{ detail.summary }}</p>
        <div class="gx-content">{{ detail.content || '（暂无详细记录，继续收集线索以补全档案）' }}</div>
        <div class="gx-modal-actions">
          <button type="button" class="gx-btn" @click="detail = null">关闭</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import SectNav from './SectNav.vue'
import { useToast } from '../composables/useToast'
import {
  gxSearch, gxSearchCategories, gxSearchHistory, gxClearSearchHistory, gxCodexDetail
} from '../api/gx'

const props = defineProps({ username: { type: String, required: true } })
const emit = defineEmits(['nav', 'logout'])
const { showToast } = useToast()

const keyword = ref('')
const activeCat = ref('')
const sort = ref('hot')
const results = ref([])
const total = ref(0)
const counts = ref({})
const history = ref([])
const detail = ref(null)
const loading = ref(false)
const error = ref('')

const categories = ['诡异', '诡物', '案件', '笔记']
const sorts = [
  { v: 'hot', t: '热度' }, { v: 'new', t: '最新' }, { v: 'risk', t: '危险等级' }
]
const sortLabel = computed(() => sorts.find(s => s.v === sort.value)?.t || '热度')

function tagList(tags) {
  return tags ? tags.split(',').map(t => t.trim()).filter(Boolean) : []
}
function fmtTime(t) {
  if (!t) return ''
  return String(t).replace('T', ' ').slice(0, 16)
}

async function loadCounts() {
  try { counts.value = await gxSearchCategories(props.username) } catch { /* ignore */ }
}
async function loadHistory() {
  try { history.value = await gxSearchHistory(props.username, 20) } catch { history.value = [] }
}
async function doSearch() {
  loading.value = true
  error.value = ''
  try {
    const data = await gxSearch({
      username: props.username,
      keyword: keyword.value.trim(),
      category: activeCat.value,
      sort: sort.value
    })
    results.value = data.list || []
    total.value = data.total || 0
    loadHistory()
    loadCounts()
  } catch (e) {
    error.value = e.message
  } finally {
    loading.value = false
  }
}
function switchCat(cat) { activeCat.value = cat; doSearch() }
function changeSort(s) { sort.value = s; doSearch() }
function reSearch(h) {
  keyword.value = h.keyword
  activeCat.value = h.category || ''
  doSearch()
}
async function clearAll() {
  try {
    await gxClearSearchHistory(props.username)
    history.value = []
    showToast('历史检索已清除')
  } catch (e) { showToast(e.message) }
}
async function clearOne(h) {
  try {
    await gxClearSearchHistory(props.username, h.id)
    history.value = history.value.filter(x => x.id !== h.id)
  } catch (e) { showToast(e.message) }
}
async function openDetail(item) {
  try { detail.value = await gxCodexDetail(item.id) } catch (e) { showToast(e.message) }
}

onMounted(() => {
  loadCounts()
  loadHistory()
  doSearch()
})
</script>

<style scoped>
.search-panel { padding-bottom: 12px; }
.search-bar {
  display: flex;
  align-items: center;
  gap: 10px;
  background: var(--card-input);
  border: 1px solid var(--border-strong);
  border-radius: 2px;
  padding: 5px 6px 5px 12px;
}
.search-bar:focus-within { border-color: var(--primary); }
.search-input {
  flex: 1;
  background: none;
  border: none;
  outline: none;
  color: var(--text);
  font-family: inherit;
  font-size: 13px;
  padding: 7px 0;
}
.search-input::placeholder { color: var(--text-dim); }
.cat-chips { margin: 14px 0 10px; }
.sort-row { display: flex; align-items: center; gap: 12px; font-size: 11px; }
.sort-label { color: var(--text-dim); letter-spacing: 1px; }
.sort-link { background: none; border: none; color: var(--text-dim); font-family: inherit; font-size: 11px; cursor: pointer; padding: 0; }
.sort-link.on { color: var(--text); }
.sort-link:hover { color: var(--text-soft); }

/* 档案列表：一行一条，细分割线 */
.result-list { list-style: none; display: flex; flex-direction: column; }
.result-row {
  display: flex;
  align-items: flex-start;
  gap: 16px;
  padding: 11px 10px;
  border-bottom: 1px solid var(--border);
  cursor: pointer;
  transition: background .25s ease;
}
.result-row:last-child { border-bottom: none; }
.result-row:hover { background: rgba(255, 255, 255, .035); }
.result-code {
  flex-shrink: 0;
  width: 62px;
  font-size: 11px;
  color: var(--text-dim);
  letter-spacing: .5px;
  padding-top: 2px;
}
.result-main { flex: 1; min-width: 0; }
.result-head { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
.result-head strong { color: var(--text); font-size: 13px; font-weight: 600; }
.flag-star { font-size: 10px; color: var(--blood-soft); border: 1px solid var(--blood); padding: 0 5px; border-radius: 2px; }
.result-summary { color: var(--text-soft); font-size: 12px; margin-top: 5px; line-height: 1.5; }
.result-meta { display: flex; flex-direction: column; align-items: flex-end; gap: 6px; flex-shrink: 0; }
.view-count { font-size: 10px; color: var(--text-dim); }
.result-go { font-size: 11px; color: var(--text-soft); }

/* 折叠区 */
.gx-fold { border: 1px solid var(--border); border-radius: 3px; background: var(--card); margin-bottom: 16px; }
.gx-fold > summary {
  list-style: none;
  cursor: pointer;
  padding: 11px 18px;
  font-size: 12px;
  letter-spacing: 2px;
  color: var(--text-dim);
  transition: color .25s ease;
}
.gx-fold > summary::-webkit-details-marker { display: none; }
.gx-fold > summary::before { content: "+ "; color: var(--text-dim); }
.gx-fold[open] > summary::before { content: "− "; }
.gx-fold > summary:hover { color: var(--text-soft); }
.fold-count { font-size: 10px; color: var(--text-dim); margin-left: 6px; }
.fold-body { padding: 0 18px 14px; border-top: 1px solid var(--border); }
.history-toolbar { display: flex; justify-content: flex-end; padding: 8px 0 4px; }
.text-btn { background: none; border: none; font-family: inherit; font-size: 11px; color: var(--text-dim); cursor: pointer; }
.text-btn:hover { color: var(--text-soft); }
.text-btn.danger:hover { color: var(--blood-soft); }

.history-list { display: flex; flex-direction: column; }
.history-item {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 8px 2px;
  border-bottom: 1px solid var(--border);
  cursor: pointer;
  opacity: .78;
}
.history-item:last-child { border-bottom: none; }
.history-item:hover { opacity: 1; }
.history-kw { color: var(--text-soft); font-size: 12px; min-width: 120px; }
.history-meta { color: var(--text-dim); font-size: 11px; flex: 1; }
.history-del { background: none; border: none; color: var(--text-dim); cursor: pointer; font-size: 15px; line-height: 1; }
.history-del:hover { color: var(--blood-soft); }

.detail-head-badges { display: flex; gap: 8px; flex-wrap: wrap; }
</style>
