import { createApp } from 'vue'
import { createPinia } from 'pinia'

import App from './App.vue'
import router from './router'
import './assets/main.css'


const app = createApp(App)

app.use(createPinia())
app.use(router)

window.addEventListener('materna:unauthorized', () => {
    if (router.currentRoute.value.path !== '/login') {
        router.replace({
            path: '/login',
            query: { redirect: router.currentRoute.value.fullPath }
        })
    }
})

app.mount('#app')
