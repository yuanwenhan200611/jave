<template>
  <nav class="navbar">
    <div class="nav-brand" @click="go('search')">
      <span class="nav-title">诡异复苏</span>
      <span class="nav-sub">驭诡局内部系统</span>
    </div>

    <ul class="nav-links">
      <li
        v-for="item in navItems"
        :key="item.key"
        :class="{ active: item.key === active }"
        @click="go(item.key)"
      >{{ item.label }}</li>
    </ul>

    <div class="nav-user">
      <button class="admin-entry" type="button" title="进入档案管理后台" @click="openAdmin">档案管理</button>
      <span class="avatar" title="查看个人状态" @click="go('status')">{{ avatarChar }}</span>
      <span class="uname">{{ username }}</span>
      <button class="logout" type="button" @click="emit('logout')">撤离</button>
    </div>
  </nav>
</template>

<script setup>
import { computed, inject } from 'vue'

const props = defineProps({
  active: { type: String, default: 'search' },
  username: { type: String, default: '调查员' }
})

const emit = defineEmits(['nav', 'logout'])
const openAdmin = inject('openAdmin', () => {})

const navItems = [
  { key: 'search', label: '检索' },
  { key: 'mission', label: '委托' },
  { key: 'explore', label: '探索' },
  { key: 'relic', label: '诡物' },
  { key: 'tame', label: '驭诡' },
  { key: 'archive', label: '档案' },
  { key: 'settings', label: '设定' },
  { key: 'base', label: '据点' },
  { key: 'status', label: '状态' }
]

const avatarChar = computed(() => (props.username ? props.username.slice(0, 1).toUpperCase() : '员'))

function go(key) { emit('nav', key) }
</script>

<style scoped>
.navbar {
  display: flex;
  align-items: center;
  gap: 26px;
  padding: 14px 6px 12px;
  border-bottom: 1px solid var(--border);
}

.nav-brand {
  display: flex;
  align-items: baseline;
  gap: 9px;
  flex-shrink: 0;
  cursor: pointer;
}
.nav-title { font-size: 15px; font-weight: 600; letter-spacing: 3px; color: var(--text); }
.nav-sub { font-size: 10px; letter-spacing: 1px; color: var(--text-dim); }

.nav-links {
  display: flex;
  align-items: center;
  gap: 2px;
  list-style: none;
  margin: 0;
  padding: 0;
  flex: 1;
}
.nav-links li {
  position: relative;
  padding: 8px 14px;
  font-size: 13px;
  letter-spacing: 2px;
  color: var(--text-dim);
  cursor: pointer;
  transition: color .25s ease;
  user-select: none;
}
.nav-links li:hover { color: var(--text-soft); }
.nav-links li.active { color: var(--text); }
.nav-links li.active::after {
  content: "";
  position: absolute;
  left: 14px;
  right: 14px;
  bottom: 2px;
  height: 1px;
  background: var(--blood-soft);
}

.nav-user { display: flex; align-items: center; gap: 12px; flex-shrink: 0; }

.admin-entry {
  padding: 4px 10px;
  border: 1px solid var(--border);
  border-radius: 2px;
  background: transparent;
  color: var(--text-dim);
  font-family: inherit;
  font-size: 11px;
  letter-spacing: 1px;
  cursor: pointer;
  transition: color .25s ease, border-color .25s ease;
}
.admin-entry:hover { color: var(--text-soft); border-color: var(--primary); }

.avatar {
  width: 26px;
  height: 26px;
  border: 1px solid var(--border-strong);
  display: grid;
  place-items: center;
  font-size: 12px;
  color: var(--text-soft);
  cursor: pointer;
}
.uname { font-size: 12px; color: var(--text-soft); letter-spacing: .5px; max-width: 110px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }

.logout {
  padding: 4px 10px;
  border: 1px solid transparent;
  border-radius: 2px;
  background: transparent;
  color: var(--text-dim);
  font-family: inherit;
  font-size: 12px;
  letter-spacing: 2px;
  cursor: pointer;
  transition: color .25s ease;
}
.logout:hover { color: var(--blood-soft); }

@media (max-width: 780px) {
  .navbar { flex-wrap: wrap; gap: 12px; padding: 12px 4px; }
  .nav-links { order: 3; width: 100%; overflow-x: auto; }
  .nav-links li { white-space: nowrap; padding: 6px 10px; letter-spacing: 1px; }
  .nav-user { margin-left: auto; }
  .nav-sub, .uname { display: none; }
}
</style>
