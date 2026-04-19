/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{ts,tsx}'],
  theme: {
    extend: {
      colors: {
        primary: {
          900: '#072a33',
          800: '#0a3d4a',
          700: '#0d4f5f',
          600: '#11697d',
          500: '#168396',
          400: '#1fa3b8',
          300: '#4dbdd0',
        },
        accent: {
          800: '#2e8a8a',
          700: '#3ea8a8',
          600: '#50baba',
          500: '#6ecece',
          400: '#8edada',
          300: '#b0e7e7',
          200: '#d4f3f3',
        },
        neutral: {
          900: '#1a1a2e',
          700: '#374151',
          500: '#6b7280',
          400: '#9ca3af',
          300: '#d1d5db',
          100: '#f3f4f6',
        },
        success: '#10b981',
        warning: '#f59e0b',
        danger: '#ef4444',
        info: '#3b82f6',
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', 'sans-serif'],
      },
      boxShadow: {
        e1: '0 1px 2px rgba(0,0,0,0.06), 0 2px 4px rgba(0,0,0,0.06)',
        e2: '0 4px 8px rgba(0,0,0,0.08), 0 2px 4px rgba(0,0,0,0.06)',
        e3: '0 10px 20px rgba(0,0,0,0.12), 0 4px 8px rgba(0,0,0,0.08)',
      },
    },
  },
  plugins: [],
};
