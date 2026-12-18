<template>
  <!-- 极简纯深灰底：驭诡局内部系统界面，无贴图、无光晕 -->
  <div class="app-bg" aria-hidden="true"></div>

  <div class="wrap" :class="{ 'is-auth': isAuthView, 'is-home': isSectView, 'is-admin': isAdminView, 'is-domain': isDomainView }">
    <BrandPanel v-if="showBrand" />

    <LoginForm
      v-if="view === 'login'"
      :initial-username="lastUsername"
      @success="handleSuccess"
      @signup="view = 'register'"
    />

    <RegisterForm
      v-else-if="view === 'register'"
      @back="view = 'login'"
      @success="handleRegistered"
    />

    <!-- 后台：独立登录页（只有登录，没有注册），登录后进入档案管理台 -->
    <AdminLoginForm
      v-else-if="view === 'adminLogin'"
      @success="handleAdminSuccess"
      @back="view = 'login'"
    />

    <AdminPage
      v-else-if="view === 'admin'"
      :admin-name="adminName"
      @back="view = currentUser ? 'status' : 'login'"
      @logout="handleAdminLogout"
    />

    <!-- 登录后的《诡异复苏》六大主页 -->
    <SearchPage
      v-else-if="view === 'search'"
      :username="currentUser"
      @nav="goSect"
      @logout="handleLogout"
    />

    <MissionPage
      v-else-if="view === 'mission'"
      :username="currentUser"
      @nav="goSect"
      @logout="handleLogout"
    />

    <ExplorePage
      v-else-if="view === 'explore'"
      :username="currentUser"
      @nav="goSect"
      @logout="handleLogout"
    />

    <RelicPage
      v-else-if="view === 'relic'"
      :username="currentUser"
      @nav="goSect"
      @logout="handleLogout"
    />

    <TamePage
      v-else-if="view === 'tame'"
      :username="currentUser"
      @nav="goSect"
      @logout="handleLogout"
    />

    <ArchivePage
      v-else-if="view === 'archive'"
      :username="currentUser"
      @nav="goSect"
      @logout="handleLogout"
    />

    <BasePage
      v-else-if="view === 'base'"
      :username="currentUser"
      @nav="goSect"
      @logout="handleLogout"
    />

    <StatePage
      v-else-if="view === 'status'"
      :username="currentUser"
      @nav="goSect"
      @logout="handleLogout"
    />

    <SettingsPage
      v-else-if="view === 'settings'"
      :username="currentUser"
      @nav="goSect"
      @logout="handleLogout"
    />

    <!-- 鬼域副本：图形化场景探索（全屏沉浸，非底部导航页） -->
    <DomainPage
      v-else-if="view === 'domain'"
      :username="currentUser"
      :instance-id="activeInstanceId"
      @back="backFromDomain"
    />
  </div>

  <ToastMessage />
</template>

<script setup>
import { computed, provide, ref, watch } from 'vue'
import BrandPanel from './components/BrandPanel.vue'
import LoginForm from './components/LoginForm.vue'
import RegisterForm from './components/RegisterForm.vue'
import AdminLoginForm from './components/AdminLoginForm.vue'
import AdminPage from './components/AdminPage.vue'
import SearchPage from './components/SearchPage.vue'
import MissionPage from './components/MissionPage.vue'
import ExplorePage from './components/ExplorePage.vue'
import RelicPage from './components/RelicPage.vue'
import TamePage from './components/TamePage.vue'
import ArchivePage from './components/ArchivePage.vue'
import BasePage from './components/BasePage.vue'
import StatePage from './components/StatePage.vue'
import SettingsPage from './components/SettingsPage.vue'
import DomainPage from './components/DomainPage.vue'
import ToastMessage from './components/ToastMessage.vue'
import { useToast } from './composables/useToast'
import { gxStatus } from './api/gx'

const { showToast } = useToast()

// 视图状态机：'login' | 'register' | 'adminLogin' | 'admin' | 'search' | 'mission' | 'explore' | 'relic' | 'tame' | 'archive' | 'base' | 'status' | 'settings'
// 主页面沿用 view 状态机切换（未引入 vue-router）
const view = ref('login')
// 「记住编号」只记住用户名：下次打开登录页自动回填，但不自动登录
const lastUsername = ref(localStorage.getItem('jiyou_remembered_username') || '')
const currentUser = ref('')
const adminName = ref('')
// 当前鬼域副本实例 id（由委托页「进入鬼域」带入）
const activeInstanceId = ref(null)

/** 登录后的主页面共用全宽面板样式 */
const SECT_VIEWS = ['search', 'mission', 'explore', 'relic', 'tame', 'archive', 'base', 'status', 'settings']
const isSectView = computed(() => SECT_VIEWS.includes(view.value))
// 鬼域副本同样全宽、无品牌栏
const isDomainView = computed(() => view.value === 'domain')
// 后台自己有完整布局：不展示品牌栏，也不套登录卡片
const isAdminView = computed(() => view.value === 'adminLogin' || view.value === 'admin')
// 登录 / 注册：朴素暗黑风格的认证卡片
const isAuthView = computed(() => view.value === 'login' || view.value === 'register')
const showBrand = computed(() => !isSectView.value && !isAdminView.value && !isDomainView.value)

// 导航栏的后台入口：通过 provide 下发，避免每个页面都转发一层事件
provide('openAdmin', () => { view.value = 'adminLogin' })
// 进入鬼域入口：委托页调用，携带副本实例 id
provide('enterDomain', enterDomain)

function handleSuccess(res) {
  currentUser.value = res.username
  lastUsername.value = res.username
  localStorage.setItem('token', res.token)
  localStorage.setItem('username', res.username)
  view.value = 'search'
}

function handleRegistered(res) {
  lastUsername.value = res.username
  view.value = 'login'
  showToast('登记完成，请使用新编号接入')
}

function handleAdminSuccess(res) {
  adminName.value = res.displayName || res.adminUsername || '收容局管理员'
  view.value = 'admin'
  showToast('管理员就位，档案管理台已就绪')
}

function handleAdminLogout() {
  adminName.value = ''
  view.value = 'adminLogin'
}

function goSect(key) {
  view.value = SECT_VIEWS.includes(key) ? key : 'search'
}

/** 从委托页进入鬼域副本 */
function enterDomain(instanceId) {
  activeInstanceId.value = instanceId
  view.value = 'domain'
}

/** 离开副本：回到委托页并同步侵蚀档位 */
function backFromDomain() {
  activeInstanceId.value = null
  view.value = 'mission'
  refreshErosion()
}

/** 侵蚀档位：>=70 高 / >=45 中 / 其余低 */
function erosionLevel(v) { return v >= 70 ? 'high' : v >= 45 ? 'mid' : 'low' }

/** 供各业务页在侵蚀变化后调用：level = low | mid | high，enabled = 设置是否开启失真 */
function syncErosion(level, enabled) {
  document.body.dataset.erosion = level
  document.body.classList.toggle('fx-distortion', !!enabled && level === 'high')
}
provide('syncErosion', syncErosion)

/** 进入任一主页时拉取一次状态，使高侵蚀失真全局生效（不只在状态页） */
async function refreshErosion() {
  if (!currentUser.value) return
  try {
    const data = await gxStatus(currentUser.value)
    const s = data.status || {}
    syncErosion(erosionLevel(s.erosion || 0), s.distortion === 1)
  } catch { /* 拉取失败时保持现状，不影响页面 */ }
}

// 仅在「高侵蚀 + 设置开启」时触发轻微失真，低侵蚀时页面完全静止不抖动。
watch(() => view.value, (v) => {
  if (v === 'login' || v === 'register' || v === 'adminLogin' || v === 'admin') {
    document.body.classList.remove('fx-distortion')
    document.body.removeAttribute('data-erosion')
  } else if (SECT_VIEWS.includes(v) || v === 'domain') {
    refreshErosion()
  }
})

function handleLogout() {
  localStorage.removeItem('token')
  localStorage.removeItem('username')
  document.body.classList.remove('fx-distortion')
  document.body.removeAttribute('data-erosion')
  currentUser.value = ''
  view.value = 'login'
}
</script>

<style scoped>
/* ===== 极简纯深灰底 ===== */
.app-bg {
  position: fixed;
  inset: 0;
  z-index: 0;
  pointer-events: none;
  background: var(--bg);
}

.wrap {
  position: relative;
  z-index: 1;
  width: 100%;
  max-width: 960px;
  margin: 0 auto;
  background: var(--p-panel);
  border: 1px solid var(--p-line-strong);
  border-radius: 4px;
  overflow: hidden;
  display: grid;
  grid-template-columns: 1fr 1fr;
}

/* 认证页容器 */
.wrap.is-auth {
  max-width: 880px;
}

/* 六大主页：外层容器透明，由内部面板负责 */
.wrap.is-home {
  display: block;
  max-width: 1280px;
  background: transparent;
  border: none;
  border-radius: 0;
  overflow: visible;
}

/* 后台登录/管理台 */
.wrap.is-admin {
  display: block;
  max-width: 1280px;
  background: transparent;
  border: none;
  border-radius: 0;
  overflow: visible;
}

/* 鬼域副本：独占全屏宽度 */
.wrap.is-domain {
  display: block;
  max-width: 100%;
  background: transparent;
  border: none;
  border-radius: 0;
  overflow: visible;
}

@media (max-width: 780px) {
  .wrap {
    grid-template-columns: 1fr;
    max-width: 440px;
  }
}
</style>
