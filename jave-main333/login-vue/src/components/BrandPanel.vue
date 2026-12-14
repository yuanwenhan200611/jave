<template>
  <aside class="brand">
    <div class="logo">
      <span class="logo-mark" aria-hidden="true">
        <svg viewBox="0 0 48 48" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M24 4c-7 5-12 11-12 19 0 9 6 15 12 21 6-6 12-12 12-21 0-8-5-14-12-19z" />
          <circle cx="24" cy="23" r="5" />
          <path d="M24 18v10M19 23h10" opacity=".55" />
        </svg>
      </span>
      <span class="logo-text">{{ title }}</span>
    </div>

    <div class="brand-copy">
      <span class="brand-kicker">诡 · 异 · 复 · 苏</span>
      <h1>诡异降临<br>规则求生</h1>
      <p>世界正在被不可名状之物侵蚀。<br>记住规则，驾驭诡物，活着收容。</p>
    </div>

    <div class="brand-foot">
      © 2026 诡秘收容局<br>
      谨记：好奇心，是活不过第一夜的诅咒
    </div>
  </aside>
</template>

<script setup>
defineProps({
  title: {
    type: String,
    default: '诡异复苏'
  },
  supportEmail: {
    type: String,
    default: 'support@workbuddy.cn'
  }
})
</script>

<style scoped>
.brand {
  position: relative;
  padding: 56px 48px;
  color: var(--p-text);
  background: #101719;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  overflow: hidden;
  border-right: 1px solid var(--p-line);
}

.brand::after {
  content: "诡";
  position: absolute;
  right: -18px;
  bottom: -46px;
  font-size: 220px;
  line-height: 1;
  color: rgba(150, 162, 170, .04);
  pointer-events: none;
  user-select: none;
}

.logo {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 18px;
  font-weight: 700;
  letter-spacing: 3px;
  position: relative;
  z-index: 1;
  color: var(--p-text);
}

.logo-mark {
  width: 38px;
  height: 38px;
  border-radius: 8px;
  background: #0a1012;
  border: 1px solid var(--p-line-strong);
  display: grid;
  place-items: center;
  color: var(--p-accent);
}

.logo-mark svg {
  width: 22px;
  height: 22px;
}

.brand-copy {
  position: relative;
  z-index: 1;
  margin-top: 40px;
}

.brand-kicker {
  display: inline-block;
  font-size: 12px;
  letter-spacing: 6px;
  color: var(--p-accent-soft);
  margin-bottom: 18px;
}

.brand-copy h1 {
  font-size: 34px;
  line-height: 1.5;
  font-weight: 700;
  letter-spacing: 4px;
  color: var(--p-text);
}

.brand-copy p {
  margin-top: 18px;
  font-size: 14px;
  line-height: 2;
  color: var(--p-text-soft);
  letter-spacing: 1px;
}

.brand-foot {
  position: relative;
  z-index: 1;
  font-size: 12px;
  color: var(--p-text-dim);
  line-height: 1.9;
  letter-spacing: 1px;
}

@media (max-width: 780px) {
  .brand {
    padding: 36px 32px;
  }
  .brand-copy {
    margin-top: 24px;
  }
  .brand-copy h1 {
    font-size: 26px;
  }
  .brand-foot {
    display: none;
  }
}
</style>
