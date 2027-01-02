colorize_dummy_svg = find_program('colorize-dummy-svg.py')
accent_colors_definitions_scss = files('accent-colors.scss.in')[0].full_path()
sucharu_colors_defs_scss = files('sucharu-colors-defs.scss')[0].full_path()

sass_utils_scss = files([
    'sass-utils.scss',
    'oklab.scss',
])

test('sass-utils',
    sassc,
    args: [
        files('test-sass-utils.scss'),
        '/dev/null',
    ])

sucharu_sass_global_paths = ['-I', meson.current_source_dir()]

sucharu_flavours = []

available_flavours = [
  'default',
  'dark',
]

foreach flavour: available_flavours
  if not get_option(flavour)
    message('skip flavour ' + flavour)
    continue
  endif
  sucharu_flavours += flavour
endforeach

foreach accent: enabled_accent_colors
  if enabled_accent_colors.contains(accent)
    sucharu_flavours += (get_option('default') ? [accent] : [])
    sucharu_flavours += (get_option('dark') ? [ accent + '-dark' ] : [])
  endif
endforeach
