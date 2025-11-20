<template>
  <div class="flex items-center border border-gray-300 rounded-lg overflow-hidden bg-white">
    <button
      type="button"
      @click="decrement"
      :disabled="modelValue <= min"
      class="px-4 py-3 bg-gray-50 hover:bg-gray-100 disabled:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed transition-colors focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-inset"
      aria-label="Decrease"
    >
      <svg class="w-5 h-5 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M20 12H4" />
      </svg>
    </button>

    <div class="flex-1 text-center px-4 py-3 font-semibold text-gray-800 text-lg min-w-[60px]">
      {{ modelValue }}
    </div>

    <button
      type="button"
      @click="increment"
      :disabled="modelValue >= max"
      class="px-4 py-3 bg-gray-50 hover:bg-gray-100 disabled:bg-gray-50 disabled:opacity-50 disabled:cursor-not-allowed transition-colors focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-inset"
      aria-label="Increase"
    >
      <svg class="w-5 h-5 text-gray-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4" />
      </svg>
    </button>
  </div>
</template>

<script>
export default {
  name: 'CounterComponent',
  props: {
    modelValue: {
      type: Number,
      required: true,
      default: 0
    },
    min: {
      type: Number,
      default: 0
    },
    max: {
      type: Number,
      default: 100
    }
  },
  emits: ['update:modelValue'],
  methods: {
    increment() {
      if (this.modelValue < this.max) {
        this.$emit('update:modelValue', this.modelValue + 1)
      }
    },
    decrement() {
      if (this.modelValue > this.min) {
        this.$emit('update:modelValue', this.modelValue - 1)
      }
    }
  }
}
</script>

