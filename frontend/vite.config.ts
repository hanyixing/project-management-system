import { defineConfig, loadEnv } from 'vite'
import vue from '@vitejs/plugin-vue'
import { resolve } from 'path'
import { readFileSync } from 'fs'
import AutoImport from 'unplugin-auto-import/vite'
import Components from 'unplugin-vue-components/vite'
import { ElementPlusResolver } from 'unplugin-vue-components/resolvers'

// 读取版本号，用于在构建产物中注入元数据
const pkg = JSON.parse(readFileSync(resolve(__dirname, 'package.json'), 'utf-8'))
const appVersion: string = pkg.version
const buildTime: string = new Date().toISOString()

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => {
  // 按 mode 加载 .env / .env.development / .env.production
  const env = loadEnv(mode, process.cwd(), '')
  const isProd = mode === 'production'

  return {
    base: env.VITE_BASE || '/',

    // 编译期常量：版本号与构建时间戳，可在前端代码中引用
    define: {
      __APP_VERSION__: JSON.stringify(appVersion),
      __BUILD_TIME__: JSON.stringify(buildTime)
    },

    plugins: [
      vue(),
      AutoImport({
        resolvers: [ElementPlusResolver()],
        imports: ['vue', 'vue-router', 'pinia', '@vueuse/core'],
        dts: true
      }),
      Components({
        resolvers: [ElementPlusResolver()]
      }),
      // 将版本号与构建时间注入 index.html，使构建产物自带可追溯的元数据
      {
        name: 'inject-build-metadata',
        transformIndexHtml(html: string) {
          return html.replace(
            '</head>',
            `  <meta name="app-version" content="${appVersion}">\n` +
              `  <meta name="build-time" content="${buildTime}">\n` +
              `  </head>`
          )
        }
      }
    ],

    resolve: {
      alias: {
        '@': resolve(__dirname, 'src')
      }
    },

    server: {
      port: Number(env.VITE_PORT) || 5173,
      proxy: {
        '/api': {
          target: env.VITE_API_TARGET || 'http://localhost:8080',
          changeOrigin: true
        }
      }
    },

    // 生产构建优化
    build: {
      outDir: 'dist',
      assetsDir: 'assets',
      target: 'es2015',
      sourcemap: !isProd,
      chunkSizeWarningLimit: 1500,
      rollupOptions: {
        output: {
          // 按依赖拆分 vendor chunk，提升缓存命中率
          manualChunks: {
            vue: ['vue', 'vue-router', 'pinia'],
            'element-plus': ['element-plus', '@element-plus/icons-vue'],
            echarts: ['echarts', 'vue-echarts']
          }
        }
      }
    }
  }
})
