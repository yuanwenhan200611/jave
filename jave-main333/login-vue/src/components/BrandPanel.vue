<template>
  <aside class="brand">
    <div class="logo">
      <span class="logo-mark" aria-hidden="true">
        <svg viewBox="0 0 48 48" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M8 42V17l16-10 16 10v25" />
          <path d="M15 42V23l9-6 9 6v19" opacity=".6" />
          <path d="M20 42V31h8v11" opacity=".4" />
        </svg>
      </span>
      <span class="logo-text">{{ title }}</span>
    </div>

    <div class="brand-copy">
      <span class="brand-kicker">天 · 魔 · 门</span>
      <h1>天魔立道<br>万法皆途</h1>
      <p>逆天而行，自在由心。<br>入我魔门，共证大道。</p>
    </div>

    <div class="brand-foot">
      © 2026 天魔门<br>
      魔道长明，薪火不灭
    </div>
  </aside>
</template>

<script setup>
defineProps({
  title: {
    type: String,
    default: '天魔门'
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
  background: #17171a;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  overflow: hidden;
  border-right: 1px solid var(--p-line);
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
  background: #101013;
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
