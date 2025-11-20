import { createApp } from 'vue'
import App from '../components/App.vue'
import '../stylesheets/application.css'

document.addEventListener('DOMContentLoaded', () => {
  const app = createApp(App)
  app.mount('#app')
})
