<template>
  <nav class="navbar">
    <div class="nav-brand" @click="go('home')">
      <span class="nav-mark">
        <svg viewBox="0 0 48 48" fill="none" stroke="#e8c66a" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M24 4 40 14v20L24 44 8 34V14z" />
          <path d="M24 14 32 18v12l-8 4-8-4V18z" opacity=".7" />
          <circle cx="24" cy="24" r="3.4" fill="#e8c66a" stroke="none" />
        </svg>
      </span>
      <span class="nav-title">寂幽门</span>
    </div>

    <ul class="nav-links">
      <li
        v-for="item in navItems"
        :key="item.key"
        :class="{ active: item.key === active }"
        @click="go(item.key)"
      >
        {{ item.label }}
      </li>
    </ul>

    <div class="nav-user">
      <button class="admin-entry" type="button" title="进入寂幽门后台管理系统" @click="openAdmin">后台管理</button>
      <span class="avatar" title="进入洞府" @click="go('profile')">
        <img v-if="isImageUrl(avatarIcon)" :src="avatarIcon" :alt="username" class="nav-avatar-img" />
        <template v-else>{{ avatarIcon || avatarChar }}</template>
      </span>
      <span class="uname">{{ username }}</span>
      <button class="logout" type="button" @click="emit('logout')">退 出</button>
    </div>
  </nav>
</template>

<script setup>
import { computed, inject, onMounted, onUnmounted, ref, watch } from 'vue'
import { fetchProfile } from '../api/profile'

const props = defineProps({
  active: { type: String, default: 'home' },
  username: { type: String, default: '道友' }
})

const emit = defineEmits(['nav', 'logout'])
// App.vue 提供；不用每个页面都再转发一层 admin 事件
const openAdmin = inject('openAdmin', () => {})

const navItems = [
  { key: 'home', label: '首页' },
  { key: 'secret', label: '秘境' },
  { key: 'skill', label: '功法阁' },
  { key: 'cultivation', label: '魔功殿' },
  { key: 'quest', label: '任务阁' },
  { key: 'market', label: '坊市' },
  { key: 'rank', label: '宗门榜' },
  { key: 'forum', label: '血辩台' },
  { key: 'profile', label: '洞府' }
]

const avatarChar = computed(() => (props.username ? props.username.slice(0, 1).toUpperCase() : '道'))
const avatarIcon = ref('')

function isImageUrl(value) {
  return typeof value === 'string' && /^https?:\/\/\S+$/i.test(value.trim())
}

async function loadAvatar() {
  if (!props.username || props.username === '道友') return
  try {
    const data = await fetchProfile(props.username)
    avatarIcon.value = (data && data.profile && data.profile.icon) || ''
  } catch {
    avatarIcon.value = ''
  }
}

/** 洞府修改档案后即时同步头像 */
function onProfileUpdated(e) {
  const d = e.detail
  if (!d || d.username !== props.username) return
  avatarIcon.value = d.icon || ''
}

onMounted(() => {
  loadAvatar()
  window.addEventListener('profile-updated', onProfileUpdated)
})
onUnmounted(() => window.removeEventListener('profile-updated', onProfileUpdated))
watch(() => props.username, loadAvatar)

function go(key) {
  emit('nav', key)
}
</script>

<style scoped>
.navbar {
  display: flex;
  align-items: center;
  gap: 24px;
  padding: 16px 28px 10px;
  /* 无底色导航条：不再压一条背景色带，直接融入全屏背景 */
  background: transparent;
  border-bottom: none;
}

.nav-brand {
  display: flex;
  align-items: center;
  gap: 10px;
  font-weight: 700;
  letter-spacing: 3px;
  color: var(--gold-soft);
  flex-shrink: 0;
  cursor: pointer;
}

.nav-mark {
  width: 32px;
  height: 32px;
  border-radius: 9px;
  background: rgba(0, 0, 0, .35);
  border: 1px solid rgba(212, 175, 55, .55);
  display: grid;
  place-items: center;
  box-shadow: 0 0 16px rgba(212, 175, 55, .25);
}

.nav-mark svg { width: 18px; height: 18px; }
.nav-title { font-size: 16px; }

.nav-links {
  display: flex;
  align-items: center;
  gap: 4px;
  list-style: none;
  margin: 0;
  padding: 0;
  flex: 1;
}

.nav-links li {
  padding: 7px 14px;
  border-radius: 9px;
  font-size: 14px;
  letter-spacing: 2px;
  color: rgba(233, 221, 205, .75);
  text-shadow: 0 1px 6px rgba(0, 0, 0, .55);
  cursor: pointer;
  transition: color .18s, background .18s;
  user-select: none;
}

.nav-links li:hover {
  color: var(--gold-soft);
  background: rgba(212, 175, 55, .12);
}

.nav-links li.active {
  color: #f7e9c4;
  background: linear-gradient(135deg, rgba(140, 15, 29, .7), rgba(200, 16, 46, .55));
  box-shadow: 0 4px 16px rgba(200, 16, 46, .35), inset 0 0 10px rgba(0, 0, 0, .25);
}

.nav-user {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-shrink: 0;
}

.admin-entry {
  padding: 6px 12px;
  border: 1px solid rgba(185, 164, 242, .5);
  border-radius: 8px;
  background: rgba(59, 33, 94, .5);
  color: var(--violet-soft);
  font-family: inherit;
  font-size: 13px;
  letter-spacing: 2px;
  cursor: pointer;
  transition: color .18s, border-color .18s, background .18s;
}

.admin-entry:hover {
  color: #f7e9c4;
  border-color: var(--gold);
  background: rgba(140, 15, 29, .6);
}

.avatar {
  width: 30px;
  height: 30px;
  border-radius: 50%;
  display: grid;
  place-items: center;
  font-size: 14px;
  font-weight: 700;
  color: #f7e9c4;
  background: linear-gradient(145deg, #8c0f1d, #c8102e);
  border: 1px solid var(--gold);
  cursor: pointer;
  transition: box-shadow .18s;
}

.avatar:hover { box-shadow: 0 0 14px rgba(212, 175, 55, .55); }
.nav-avatar-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  border-radius: 50%;
  display: block;
}

.uname {
  font-size: 13px;
  color: var(--text);
  letter-spacing: 1px;
  max-width: 120px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.logout {
  padding: 6px 12px;
  border: 1px solid var(--border-strong);
  border-radius: 8px;
  background: rgba(12, 8, 18, .6);
  color: var(--text-soft);
  font-family: inherit;
  font-size: 13px;
  letter-spacing: 2px;
  cursor: pointer;
  transition: color .18s, border-color .18s;
}

.logout:hover {
  color: var(--gold-soft);
  border-color: var(--gold);
}

@media (max-width: 780px) {
  .navbar { flex-wrap: wrap; gap: 12px; padding: 12px 18px; }
  .nav-links { order: 3; width: 100%; overflow-x: auto; flex-wrap: nowrap; }
  /* 九个导航项在窄屏需保持单行（横向滚动），否则文字会被挤成竖排 */
  .nav-links li { white-space: nowrap; padding: 6px 12px; font-size: 13px; letter-spacing: 1px; }
  .nav-user { margin-left: auto; }
  .uname { display: none; }
  .admin-entry { padding: 5px 8px; font-size: 12px; letter-spacing: 1px; }
}
</style>
