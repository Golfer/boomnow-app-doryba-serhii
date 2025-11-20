<template>
  <div class="min-h-screen bg-gradient-to-br from-blue-50 to-indigo-100 py-8 px-4">
    <div class="max-w-6xl mx-auto">
      <!-- Header -->
      <div class="text-center mb-8">
        <h1 class="text-5xl font-bold text-gray-900 mb-2">
          Boomnow Booking
        </h1>
        <p class="text-gray-600 text-lg">
          Find and book your perfect stay
        </p>
      </div>

      <!-- Booking Form Card -->
      <div class="bg-white rounded-2xl shadow-xl p-8 mb-6">
        <h2 class="text-2xl font-semibold text-gray-800 mb-6">
          Search for Accommodations
        </h2>

        <form @submit.prevent="fetchData" class="space-y-6">
          <!-- Location Field -->
          <div>
            <label for="location" class="block text-sm font-medium text-gray-700 mb-2">
              <span class="flex items-center">
                <svg class="w-5 h-5 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17.657 16.657L13.414 20.9a1.998 1.998 0 01-2.827 0l-4.244-4.243a8 8 0 1111.314 0z" />
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 11a3 3 0 11-6 0 3 3 0 016 0z" />
                </svg>
                Location
              </span>
            </label>
            <input
              id="location"
              v-model="formData.location"
              type="text"
              placeholder="e.g., New York"
              required
              class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 transition-all"
            />
          </div>

          <!-- Date Fields -->
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <!-- Check-in Date -->
            <div>
              <label for="checkin" class="block text-sm font-medium text-gray-700 mb-2">
                <span class="flex items-center">
                  <svg class="w-5 h-5 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" />
                  </svg>
                  Check-in
                </span>
              </label>
              <input
                id="checkin"
                v-model="formData.checkIn"
                type="date"
                :min="minDate"
                required
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 transition-all"
              />
            </div>

            <!-- Check-out Date -->
            <div>
              <label for="checkout" class="block text-sm font-medium text-gray-700 mb-2">
                <span class="flex items-center">
                  <svg class="w-5 h-5 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" />
                  </svg>
                  Check-out
                </span>
              </label>
              <input
                id="checkout"
                v-model="formData.checkOut"
                type="date"
                :min="formData.checkIn || minDate"
                required
                class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500 transition-all"
              />
            </div>
          </div>

          <!-- Guests Section -->
          <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <!-- Adults Counter -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                <span class="flex items-center">
                  <svg class="w-5 h-5 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z" />
                  </svg>
                  Adults
                </span>
              </label>
              <CounterComponent
                v-model="formData.adults"
                :min="1"
                :max="20"
              />
            </div>

            <!-- Children Counter -->
            <div>
              <label class="block text-sm font-medium text-gray-700 mb-2">
                <span class="flex items-center">
                  <svg class="w-5 h-5 mr-2 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z" />
                  </svg>
                  Children
                </span>
              </label>
              <CounterComponent
                v-model="formData.children"
                :min="0"
                :max="20"
              />
            </div>
          </div>

          <!-- Submit Button -->
          <button
            type="submit"
            :disabled="loading"
            class="w-full bg-gradient-to-r from-blue-600 to-indigo-600 text-white py-4 px-6 rounded-lg font-semibold text-lg hover:from-blue-700 hover:to-indigo-700 disabled:from-gray-400 disabled:to-gray-500 disabled:cursor-not-allowed transition-all transform hover:scale-[1.02] active:scale-[0.98] shadow-lg hover:shadow-xl"
          >
            <span v-if="loading" class="flex items-center justify-center">
              <svg class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
              </svg>
              Searching...
            </span>
            <span v-else class="flex items-center justify-center">
              <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z" />
              </svg>
              Search Accommodations
            </span>
          </button>
        </form>
      </div>

      <!-- Error Message -->
      <div v-if="error" class="bg-red-50 border-l-4 border-red-500 rounded-lg p-4 mb-6 shadow-md">
        <div class="flex items-center">
          <svg class="w-6 h-6 text-red-500 mr-3" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
          </svg>
          <div>
            <h3 class="text-red-800 font-semibold mb-1">Error</h3>
            <p class="text-red-600">{{ error }}</p>
          </div>
        </div>
      </div>

      <!-- Results Section -->
      <div v-if="response" class="bg-white rounded-2xl shadow-xl p-8">
        <div class="flex justify-between items-center mb-6">
          <h2 class="text-2xl font-semibold text-gray-800">
            Search Results
          </h2>
          <span v-if="cached" class="bg-green-100 text-green-800 text-xs font-semibold px-3 py-1 rounded-full flex items-center">
            <svg class="w-4 h-4 mr-1" fill="currentColor" viewBox="0 0 20 20">
              <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd" />
            </svg>
            Cached
          </span>
        </div>
        <div class="bg-gray-50 rounded-lg p-6 overflow-x-auto">
          <pre class="text-sm text-gray-800 whitespace-pre-wrap">{{ formattedResponse }}</pre>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, computed } from 'vue'
import CounterComponent from './CounterComponent.vue'

export default {
  name: 'App',
  components: {
    CounterComponent
  },
  setup() {
    const formData = ref({
      location: 'New York',
      checkIn: '',
      checkOut: '',
      adults: 1,
      children: 0
    })

    const response = ref(null)
    const error = ref(null)
    const loading = ref(false)
    const cached = ref(false)

    // Get today's date for min date validation
    const minDate = computed(() => {
      const today = new Date()
      return today.toISOString().split('T')[0]
    })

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
        // Build query parameters from form data
        const params = {
          location: formData.value.location,
          check_in: formData.value.checkIn,
          check_out: formData.value.checkOut,
          adults: formData.value.adults,
          children: formData.value.children
        }

        const queryString = new URLSearchParams({
          endpoint: 'search', // or whatever endpoint you need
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
        }
      } catch (err) {
        error.value = err.message || 'An error occurred while fetching data'
      } finally {
        loading.value = false
      }
    }

    // Set default dates (check-in: today, check-out: tomorrow)
    const today = new Date()
    const tomorrow = new Date(today)
    tomorrow.setDate(tomorrow.getDate() + 1)
    formData.value.checkIn = today.toISOString().split('T')[0]
    formData.value.checkOut = tomorrow.toISOString().split('T')[0]

    return {
      formData,
      response,
      error,
      loading,
      cached,
      minDate,
      formattedResponse,
      fetchData
    }
  }
}
</script>
