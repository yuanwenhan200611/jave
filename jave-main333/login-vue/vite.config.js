import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { viteSingleFile } from 'vite-plugin-singlefile'

export default defineConfig({
  // 相对路径 + 单文件打包：dist/index.html 双击即可在浏览器打开，无需服务器
  base: './',
  plugins: [vue(), viteSingleFile()],
  server: {
    // 监听所有网卡（0.0.0.0）：本机用 localhost 访问，局域网用当前实际 IP 访问
    // 不写死 IP，避免换网络/重置后 IP 变化导致 EADDRNOTAVAIL 起不来
    host: true,
    port: 5173,
    open: false,
    // 开发环境代理：前端 /api 请求转发到本机 Spring Boot 后端
    proxy: {
      '/api': {
        target: 'http://127.0.0.1:8081',
        changeOrigin: true
      }
    }
  },
  build: {
    outDir: 'dist'
  }
})
