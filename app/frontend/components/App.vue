<template>
  <div class="min-h-screen bg-gray-100 py-8">
    <div class="max-w-4xl mx-auto px-4">
      <h1 class="text-4xl font-bold text-gray-900 mb-8 text-center">
        Boomnow API Client
      </h1>

      <div class="bg-white rounded-lg shadow-lg p-6 mb-6">
        <h2 class="text-2xl font-semibold text-gray-800 mb-4">
          Make API Request
        </h2>

        <div class="space-y-4">
          <div>
            <label for="endpoint" class="block text-sm font-medium text-gray-700 mb-2">
              API Endpoint
            </label>
            <input
              id="endpoint"
              v-model="endpoint"
              type="text"
              placeholder="e.g., users, products, orders"
              class="w-full px-4 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-blue-500 focus:border-blue-500"
            />
          </div>

          <div>
            <label for="params" class="block text-sm font-medium text-gray-700 mb-2">
              Query Parameters (JSON)
            </label>
            <textarea
              id="params"
              v-model="paramsJson"
              rows="4"
              placeholder='{"key": "value"}'
              class="w-full px-4 py-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-blue-500 focus:border-blue-500 font-mono text-sm"
            ></textarea>
          </div>

          <button
            @click="fetchData"
            :disabled="loading"
            class="w-full bg-blue-600 text-white py-3 px-6 rounded-md font-semibold hover:bg-blue-700 disabled:bg-gray-400 disabled:cursor-not-allowed transition-colors"
          >
            <span v-if="loading">Loading...</span>
            <span v-else>Fetch Data</span>
          </button>
        </div>
      </div>

      <div v-if="error" class="bg-red-50 border border-red-200 rounded-lg p-4 mb-6">
        <h3 class="text-red-800 font-semibold mb-2">Error</h3>
        <p class="text-red-600">{{ error }}</p>
      </div>

      <div v-if="response" class="bg-white rounded-lg shadow-lg p-6">
        <div class="flex justify-between items-center mb-4">
          <h2 class="text-2xl font-semibold text-gray-800">
            Response
          </h2>
          <span v-if="cached" class="bg-green-100 text-green-800 text-xs font-semibold px-3 py-1 rounded-full">
            Cached
          </span>
        </div>
        <pre class="bg-gray-50 p-4 rounded-md overflow-x-auto text-sm">{{ formattedResponse }}</pre>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, computed } from 'vue'

export default {
  name: 'App',
  setup() {
    const endpoint = ref('')
    const paramsJson = ref('{}')
    const response = ref(null)
    const error = ref(null)
    const loading = ref(false)
    const cached = ref(false)

    const formattedResponse = computed(() => {
      if (!response.value) return ''
      return JSON.stringify(response.value, null, 2)
    })

    const fetchData = async () => {
      error.value = null
      response.value = null
      cached.value = false
      loading.value = true

      try {
        let params = {}
        if (paramsJson.value.trim()) {
          params = JSON.parse(paramsJson.value)
        }

        const queryString = new URLSearchParams({
          endpoint: endpoint.value || 'default',
          ...params
        }).toString()

        const url = `/api/boomnow/fetch?${queryString}`
        const res = await fetch(url, {
          method: 'GET',
          headers: {
            'Content-Type': 'application/json',
            'X-CSRF-Token': document.querySelector('meta[name="csrf-token"]')?.getAttribute('content')
          }
        })

        const data = await res.json()

        if (data.error) {
          error.value = data.error
        } else {
          response.value = data
          // Note: In a real app, you might want to check response headers for cache status
        }
      } catch (err) {
        error.value = err.message || 'An error occurred while fetching data'
      } finally {
        loading.value = false
      }
    }

    return {
      endpoint,
      paramsJson,
      response,
      error,
      loading,
      cached,
      formattedResponse,
      fetchData
    }
  }
}
</script>

