/** @type {import('tailwindcss').Config} */
export default {
  darkMode: 'class',
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        brand: {
          50: '#fef2f2',
          100: '#fde3e4',
          200: '#fccbcd',
          300: '#f9a6a9',
          400: '#f47277',
          500: '#ed3237',
          600: '#d92328',
          700: '#b71b1f',
          800: '#971a1e',
          900: '#7d1c1f',
          950: '#44090b',
        },
        navy: {
          950: '#0b162c',
          900: '#0f1f3d',
          800: '#162749',
          700: '#1c325d',
          600: '#233f75',
        },
      },
    },
  },
  plugins: [],
}
