project('Sucharu',
  version: '0.1.6',
  meson_version: '>= 1.4.0',
  license: ['GPL3', 'CC BY-SA 4.0'],
  default_options: ['prefix=/usr']
)

fs = import('fs')
gnome = import('gnome')

python = find_program('python3')
sassc = find_program('sassc')

enabled_accent_colors = get_option('accent-colors')
subdir('common')

components = [
  'gtk',
  'icons',
  # 'cursors'
]

foreach component: components
  if not get_option(component)
    message('skip component ' + component)
    continue
  endif

  message('\n\tBuilding component ' + component)
  subdir(component)

endforeach
