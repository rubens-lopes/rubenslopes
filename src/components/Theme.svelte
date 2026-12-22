<script lang="ts">
import Sun from '$svgs/sun.svelte'
import Moon from '$svgs/moon.svelte'
import {
  lightsOut,
  letThereBeLight,
  type ThemeOptions,
} from '$scripts/theme'

let { theme }: { theme: ThemeOptions } = $props()

const isDarkTheme = $derived(theme === `dark`)
const IconComponent = $derived(isDarkTheme ? Moon : Sun)
</script>

<button
  type="button"
  aria-label={isDarkTheme ? `Dark mode` : `Light mode`}
  onclick={() => (isDarkTheme ? lightsOut() : letThereBeLight())}
  class={`py-2 px-3 rounded-md ${isDarkTheme ? `dark:bg-onyx` : `bg-metallic-red dark:bg-transparent`}`}
>
  <IconComponent class={`${isDarkTheme ? `stroke-metallic-red` : `stroke-white`} dark:stroke-white rounded-full size-6`} />
</button>
