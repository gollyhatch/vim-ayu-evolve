" ayu_evolve.vim - Vim port of Helix's ayu_evolve theme.
"
" The source theme is a small overlay on ayu_dark:
"   /usr/lib/helix/runtime/themes/ayu_evolve.toml
"   /usr/lib/helix/runtime/themes/ayu_dark.toml
"
" Colors below are the effective palette after inheritance. Helix scopes map
" to Vim groups as closely as the two highlighting models allow. For Neovim,
" tree-sitter captures and LSP diagnostic groups are also defined.

set background=dark

if has('termguicolors') && !exists('g:ayu_evolve_no_termguicolors')
  set termguicolors
endif

highlight clear
if exists('syntax_on')
  syntax reset
endif

let g:colors_name = 'ayu_evolve'

" Palette: effective values from ayu_evolve and its ayu_dark parent.
let s:background    = '#020202'
let s:gutter_bg     = '#0a0a0a'
let s:foreground    = '#bfbdb6'
let s:black         = '#0D0D0D'
let s:blue          = '#59c2ff'
let s:cyan          = '#73b8ff'
let s:dark_gray     = '#2d3640'
let s:gray          = '#5c6773'
let s:green         = '#aad94c'
let s:magenta       = '#d2a6ff'
let s:orange        = '#ff8f40'
let s:red           = '#DD3E25'
let s:yellow        = '#e6b450'
let s:light_gray    = '#dedede'
let s:vibrant_orange = '#FF8732'
let s:vibrant_yellow = '#CFCA0D'
let s:white         = '#ffffff'  " Helix maps "white" to ANSI white; GUI approximation.
let s:popup_fg      = '#7B91b3'
let s:inlay_bg      = '#302a20'

" Convert a #RRGGBB value to the nearest xterm-256 color for cterm fallback.
let s:cterm_cache = {}

function! s:cterm(hex) abort
  if has_key(s:cterm_cache, a:hex)
    return s:cterm_cache[a:hex]
  endif

  let l:r = str2nr(strpart(a:hex, 1, 2), 16)
  let l:g = str2nr(strpart(a:hex, 3, 2), 16)
  let l:b = str2nr(strpart(a:hex, 5, 2), 16)

  let l:levels = [0, 95, 135, 175, 215, 255]
  let l:best = 16
  let l:best_dist = 1000000

  for l:ri in range(6)
    for l:gi in range(6)
      for l:bi in range(6)
        let l:cr = l:levels[l:ri]
        let l:cg = l:levels[l:gi]
        let l:cb = l:levels[l:bi]
        let l:dist = (l:r - l:cr) * (l:r - l:cr)
              \ + (l:g - l:cg) * (l:g - l:cg)
              \ + (l:b - l:cb) * (l:b - l:cb)
        if l:dist < l:best_dist
          let l:best_dist = l:dist
          let l:best = 16 + 36 * l:ri + 6 * l:gi + l:bi
        endif
      endfor
    endfor
  endfor

  for l:i in range(24)
    let l:v = 8 + 10 * l:i
    let l:dist = (l:r - l:v) * (l:r - l:v)
          \ + (l:g - l:v) * (l:g - l:v)
          \ + (l:b - l:v) * (l:b - l:v)
    if l:dist < l:best_dist
      let l:best_dist = l:dist
      let l:best = 232 + l:i
    endif
  endfor

  let s:cterm_cache[a:hex] = l:best
  return l:best
endfunction

function! s:hi(group, fg, bg, attrs) abort
  let l:cmd = 'highlight ' . a:group
  if a:fg !=# ''
    let l:cmd .= ' guifg=' . a:fg . ' ctermfg=' . s:cterm(a:fg)
  else
    let l:cmd .= ' guifg=NONE ctermfg=NONE'
  endif
  if a:bg !=# ''
    let l:cmd .= ' guibg=' . a:bg . ' ctermbg=' . s:cterm(a:bg)
  else
    let l:cmd .= ' guibg=NONE ctermbg=NONE'
  endif
  if a:attrs !=# ''
    let l:attrs = substitute(a:attrs, 'undercurl', 'underline', 'g')
    let l:cmd .= ' term=' . l:attrs . ' gui=' . a:attrs . ' cterm=' . l:attrs
  else
    let l:cmd .= ' term=NONE gui=NONE cterm=NONE'
  endif
  execute l:cmd
endfunction

function! s:undercurl(group, color) abort
  execute 'highlight ' . a:group
        \ . ' term=NONE guifg=NONE guibg=NONE gui=undercurl guisp=' . a:color
        \ . ' ctermfg=NONE ctermbg=NONE cterm=underline'
endfunction

" Editor interface
call s:hi('Normal', s:foreground, s:background, '')
call s:hi('NormalNC', s:foreground, s:background, '')
call s:hi('NormalFloat', s:popup_fg, s:black, '')
call s:hi('FloatBorder', s:dark_gray, s:black, '')
call s:hi('FloatTitle', s:orange, s:black, 'bold')
call s:hi('ColorColumn', '', s:black, '')
call s:hi('Conceal', s:gray, '', '')
call s:hi('Cursor', s:dark_gray, s:orange, '')
call s:hi('lCursor', s:dark_gray, s:orange, '')
call s:hi('CursorIM', s:dark_gray, s:orange, '')
call s:hi('TermCursor', s:dark_gray, s:orange, '')
call s:hi('iCursor', s:dark_gray, s:green, '')
call s:hi('vCursor', s:dark_gray, s:magenta, '')
call s:hi('CursorLine', '', s:black, '')
call s:hi('CursorColumn', '', s:black, '')
call s:hi('CursorLineNr', s:gray, s:gutter_bg, '')
call s:hi('LineNr', s:dark_gray, s:gutter_bg, '')
call s:hi('LineNrAbove', s:dark_gray, s:gutter_bg, '')
call s:hi('LineNrBelow', s:dark_gray, s:gutter_bg, '')
call s:hi('SignColumn', s:dark_gray, s:gutter_bg, '')
call s:hi('Folded', s:gray, s:black, '')
call s:hi('FoldColumn', s:dark_gray, s:gutter_bg, '')
call s:hi('Directory', s:foreground, '', '')
call s:hi('ErrorMsg', s:red, '', '')
call s:hi('WarningMsg', s:vibrant_orange, '', '')
call s:hi('MoreMsg', s:foreground, '', '')
call s:hi('ModeMsg', s:foreground, '', '')
call s:hi('Question', s:foreground, '', '')
call s:hi('WildMenu', s:background, s:gray, '')
call s:hi('MatchParen', s:orange, '', '')
call s:hi('NonText', s:dark_gray, '', '')
call s:hi('SpecialKey', s:dark_gray, '', '')
call s:hi('Whitespace', s:dark_gray, '', '')
call s:hi('EndOfBuffer', s:dark_gray, '', '')
call s:hi('Pmenu', s:foreground, s:black, '')
call s:hi('PmenuSel', s:background, s:gray, '')
call s:hi('PmenuSbar', '', s:black, '')
call s:hi('PmenuThumb', '', s:dark_gray, '')
call s:hi('StatusLine', s:background, s:blue, '')
call s:hi('StatusLineNC', s:foreground, s:black, '')
call s:hi('TabLine', s:light_gray, s:background, '')
call s:hi('TabLineSel', s:light_gray, s:dark_gray, '')
call s:hi('TabLineFill', '', s:background, '')
call s:hi('Title', s:orange, '', '')
call s:hi('Visual', '', s:dark_gray, '')
call s:hi('VisualNOS', '', s:dark_gray, '')
call s:hi('Search', s:foreground, s:dark_gray, '')
call s:hi('IncSearch', s:background, s:orange, '')
call s:hi('QuickFixLine', '', s:black, '')
call s:hi('qfFileName', s:blue, '', '')
call s:hi('qfLineNr', s:yellow, '', '')
call s:hi('qfError', s:red, '', '')
call s:hi('MsgArea', s:foreground, s:black, '')
call s:hi('MsgSeparator', s:dark_gray, s:black, '')
call s:hi('WinSeparator', s:dark_gray, '', '')
call s:hi('VertSplit', s:dark_gray, '', '')
call s:hi('CursorLineSign', s:dark_gray, s:black, '')
call s:hi('CursorLineFold', s:gray, s:black, '')

" Diff
call s:hi('DiffAdd', s:green, '', '')
call s:hi('DiffChange', s:yellow, '', '')
call s:hi('DiffDelete', s:red, '', '')
call s:hi('DiffText', s:background, s:yellow, '')
call s:hi('diffOldFile', s:red, '', '')
call s:hi('diffNewFile', s:green, '', '')
call s:hi('diffFile', s:blue, '', '')
call s:hi('diffLine', s:gray, '', '')
call s:hi('diffNoEOL', s:gray, '', '')
call s:hi('diffAdded', s:green, '', '')
call s:hi('diffRemoved', s:red, '', '')
call s:hi('diffChanged', s:yellow, '', '')
call s:hi('Added', s:green, '', '')
call s:hi('Changed', s:yellow, '', '')
call s:hi('Removed', s:red, '', '')

" Standard syntax groups
call s:hi('Comment', s:gray, '', 'italic')
call s:hi('Constant', s:magenta, '', '')
call s:hi('String', s:green, '', '')
call s:hi('Character', s:magenta, '', '')
call s:hi('Number', s:magenta, '', '')
call s:hi('Boolean', s:magenta, '', '')
call s:hi('Float', s:magenta, '', '')
call s:hi('Identifier', s:light_gray, '', '')
call s:hi('Function', s:yellow, '', '')
call s:hi('Statement', s:orange, '', '')
call s:hi('Conditional', s:orange, '', '')
call s:hi('Repeat', s:orange, '', '')
call s:hi('Label', s:orange, '', '')
call s:hi('Operator', s:orange, '', '')
call s:hi('Keyword', s:orange, '', '')
call s:hi('Exception', s:orange, '', '')
call s:hi('PreProc', s:yellow, '', '')
call s:hi('Include', s:yellow, '', '')
call s:hi('Define', s:yellow, '', '')
call s:hi('Macro', s:yellow, '', '')
call s:hi('PreCondit', s:yellow, '', '')
call s:hi('Type', s:blue, '', '')
call s:hi('StorageClass', s:yellow, '', '')
call s:hi('Structure', s:yellow, '', '')
call s:hi('Typedef', s:yellow, '', '')
call s:hi('Special', s:orange, '', '')
call s:hi('SpecialChar', s:yellow, '', '')
call s:hi('Tag', s:blue, '', '')
call s:hi('Delimiter', s:foreground, '', '')
call s:hi('SpecialComment', s:gray, '', 'italic')
call s:hi('Debug', s:orange, '', '')
call s:hi('Underlined', s:blue, '', 'underline')
call s:hi('Ignore', s:gray, '', '')
call s:hi('Error', s:red, '', '')
call s:hi('Todo', s:orange, '', 'bold')

" Spelling and diagnostics use the undercurl colors from the Helix theme.
call s:undercurl('SpellBad', s:red)
call s:undercurl('SpellCap', s:vibrant_orange)
call s:undercurl('SpellLocal', s:white)
call s:undercurl('SpellRare', s:vibrant_yellow)

" Common filetype groups
call s:hi('htmlTag', s:blue, '', '')
call s:hi('htmlEndTag', s:blue, '', '')
call s:hi('htmlTagName', s:blue, '', '')
call s:hi('htmlSpecialTagName', s:blue, '', '')
call s:hi('htmlArg', s:foreground, '', '')
call s:hi('htmlString', s:green, '', '')
call s:hi('htmlComment', s:gray, '', 'italic')
call s:hi('htmlCommentPart', s:gray, '', 'italic')
call s:hi('htmlSpecialChar', s:yellow, '', '')

call s:hi('cssTagName', s:blue, '', '')
call s:hi('cssClassName', s:orange, '', '')
call s:hi('cssIdentifier', s:orange, '', '')
call s:hi('cssId', s:orange, '', '')
call s:hi('cssPseudoClassId', s:foreground, '', '')
call s:hi('cssPseudoClassLang', s:foreground, '', '')
call s:hi('cssProperty', s:light_gray, '', '')
call s:hi('cssProp', s:light_gray, '', '')
call s:hi('cssString', s:green, '', '')
call s:hi('cssStringQ', s:green, '', '')
call s:hi('cssColor', s:yellow, '', '')
call s:hi('cssNumber', s:magenta, '', '')
call s:hi('cssValue', s:magenta, '', '')
call s:hi('cssUnitDecorators', s:orange, '', '')
call s:hi('cssFunctionName', s:yellow, '', '')
call s:hi('cssImportant', s:orange, '', '')
call s:hi('cssAtKeyword', s:orange, '', '')
call s:hi('cssComment', s:gray, '', 'italic')

call s:hi('jsFunction', s:yellow, '', '')
call s:hi('jsFuncName', s:yellow, '', '')
call s:hi('jsFuncCall', s:yellow, '', '')
call s:hi('jsFunctionKey', s:yellow, '', '')
call s:hi('jsArrowFunction', s:orange, '', '')
call s:hi('jsKeyword', s:orange, '', '')
call s:hi('jsOperator', s:orange, '', '')
call s:hi('jsNull', s:magenta, '', '')
call s:hi('jsBooleanTrue', s:magenta, '', '')
call s:hi('jsBooleanFalse', s:magenta, '', '')
call s:hi('jsNumber', s:magenta, '', '')
call s:hi('jsString', s:green, '', '')
call s:hi('jsTemplateString', s:green, '', '')
call s:hi('jsRegexpString', s:orange, '', '')
call s:hi('jsThis', s:light_gray, '', '')
call s:hi('jsSpecial', s:yellow, '', '')
call s:hi('jsComment', s:gray, '', 'italic')
call s:hi('jsClassDefinition', s:blue, '', '')
call s:hi('jsClassKeyword', s:orange, '', '')
call s:hi('jsClassFunc', s:yellow, '', '')
call s:hi('jsObjectKey', s:light_gray, '', '')

call s:hi('javaScriptComment', s:gray, '', 'italic')
call s:hi('javaScriptLineComment', s:gray, '', 'italic')
call s:hi('javaScriptCommentTodo', s:orange, '', 'bold')
call s:hi('javaScriptSpecial', s:yellow, '', '')
call s:hi('javaScriptSpecialCharacter', s:yellow, '', '')
call s:hi('javaScriptStringS', s:green, '', '')
call s:hi('javaScriptStringD', s:green, '', '')
call s:hi('javaScriptStringT', s:green, '', '')
call s:hi('javaScriptCharacter', s:magenta, '', '')
call s:hi('javaScriptNumber', s:magenta, '', '')
call s:hi('javaScriptConditional', s:orange, '', '')
call s:hi('javaScriptRepeat', s:orange, '', '')
call s:hi('javaScriptBranch', s:orange, '', '')
call s:hi('javaScriptOperator', s:orange, '', '')
call s:hi('javaScriptType', s:blue, '', '')
call s:hi('javaScriptStatement', s:orange, '', '')
call s:hi('javaScriptFunction', s:orange, '', '')
call s:hi('javaScriptBraces', s:foreground, '', '')
call s:hi('javaScriptError', s:red, '', '')
call s:hi('javaScriptNull', s:magenta, '', '')
call s:hi('javaScriptBoolean', s:magenta, '', '')
call s:hi('javaScriptRegexpString', s:orange, '', '')
call s:hi('javaScriptIdentifier', s:light_gray, '', '')
call s:hi('javaScriptLabel', s:orange, '', '')
call s:hi('javaScriptException', s:orange, '', '')
call s:hi('javaScriptMessage', s:light_gray, '', '')
call s:hi('javaScriptGlobal', s:light_gray, '', '')
call s:hi('javaScriptMember', s:light_gray, '', '')
call s:hi('javaScriptDeprecated', s:red, '', '')
call s:hi('javaScriptReserved', s:orange, '', '')
call s:hi('javaScriptModifier', s:magenta, '', '')
call s:hi('javaScriptDebug', s:orange, '', '')
call s:hi('javaScriptConstant', s:magenta, '', '')
call s:hi('javaScriptEmbed', s:foreground, '', '')

call s:hi('pythonStatement', s:orange, '', '')
call s:hi('pythonConditional', s:orange, '', '')
call s:hi('pythonRepeat', s:orange, '', '')
call s:hi('pythonOperator', s:orange, '', '')
call s:hi('pythonException', s:orange, '', '')
call s:hi('pythonInclude', s:orange, '', '')
call s:hi('pythonFunction', s:yellow, '', '')
call s:hi('pythonBuiltinFunc', s:yellow, '', '')
call s:hi('pythonBuiltinType', s:blue, '', '')
call s:hi('pythonBuiltinObj', s:light_gray, '', '')
call s:hi('pythonBuiltin', s:yellow, '', '')
call s:hi('pythonString', s:green, '', '')
call s:hi('pythonNumber', s:magenta, '', '')
call s:hi('pythonBoolean', s:magenta, '', '')
call s:hi('pythonConstant', s:magenta, '', '')
call s:hi('pythonComment', s:gray, '', 'italic')
call s:hi('pythonDecorator', s:foreground, '', '')
call s:hi('pythonDecoratorName', s:yellow, '', '')
call s:hi('pythonClass', s:blue, '', '')
call s:hi('pythonClassName', s:blue, '', '')
call s:hi('pythonClassVar', s:light_gray, '', '')
call s:hi('pythonEscape', s:yellow, '', '')
call s:hi('pythonUnicodeEscape', s:yellow, '', '')
call s:hi('pythonFStringDelimiter', s:green, '', '')
call s:hi('pythonExceptions', s:blue, '', 'italic')

call s:hi('rustKeyword', s:orange, '', '')
call s:hi('rustStorage', s:magenta, '', '')
call s:hi('rustModifier', s:magenta, '', '')
call s:hi('rustDynKeyword', s:magenta, '', '')
call s:hi('rustTypedef', s:yellow, '', '')
call s:hi('rustStructure', s:yellow, '', '')
call s:hi('rustUnion', s:yellow, '', '')
call s:hi('rustIdentifier', s:light_gray, '', '')
call s:hi('rustType', s:blue, '', '')
call s:hi('rustBuiltinType', s:blue, '', 'italic')
call s:hi('rustTrait', s:blue, '', '')
call s:hi('rustDerive', s:orange, '', '')
call s:hi('rustFuncName', s:yellow, '', '')
call s:hi('rustFuncCall', s:yellow, '', '')
call s:hi('rustMacro', s:yellow, '', '')
call s:hi('rustString', s:green, '', '')
call s:hi('rustCharacter', s:magenta, '', '')
call s:hi('rustNumber', s:magenta, '', '')
call s:hi('rustBoolean', s:magenta, '', '')
call s:hi('rustCommentLine', s:gray, '', 'italic')
call s:hi('rustCommentBlock', s:gray, '', 'italic')
call s:hi('rustLifetime', s:orange, '', '')
call s:hi('rustAttribute', s:orange, '', '')

call s:hi('goKeyword', s:orange, '', '')
call s:hi('goType', s:blue, '', 'italic')
call s:hi('goTypeName', s:blue, '', '')
call s:hi('goSignedInts', s:blue, '', 'italic')
call s:hi('goUnsignedInts', s:blue, '', 'italic')
call s:hi('goFloats', s:blue, '', 'italic')
call s:hi('goComplexes', s:blue, '', 'italic')
call s:hi('goBuiltins', s:yellow, '', '')
call s:hi('goPredefinedIdentifiers', s:magenta, '', '')
call s:hi('goFunction', s:yellow, '', '')
call s:hi('goFunctionCall', s:yellow, '', '')
call s:hi('goString', s:green, '', '')
call s:hi('goRawString', s:green, '', '')
call s:hi('goNumber', s:magenta, '', '')
call s:hi('goComment', s:gray, '', 'italic')
call s:hi('goOperator', s:orange, '', '')
call s:hi('goPackage', s:orange, '', '')
call s:hi('goImport', s:orange, '', '')
call s:hi('goVar', s:yellow, '', '')
call s:hi('goConst', s:magenta, '', '')
call s:hi('goDeclaration', s:orange, '', '')
call s:hi('goTypeDecl', s:orange, '', '')
call s:hi('goDeclType', s:orange, '', '')
call s:hi('goSpecialString', s:yellow, '', '')
call s:hi('goField', s:light_gray, '', '')

call s:hi('cType', s:blue, '', 'italic')
call s:hi('cStorageClass', s:magenta, '', '')
call s:hi('cStructure', s:yellow, '', '')
call s:hi('cFunction', s:yellow, '', '')
call s:hi('cStatement', s:orange, '', '')
call s:hi('cConditional', s:orange, '', '')
call s:hi('cRepeat', s:orange, '', '')
call s:hi('cLabel', s:orange, '', '')
call s:hi('cOperator', s:orange, '', '')
call s:hi('cString', s:green, '', '')
call s:hi('cSpecial', s:magenta, '', '')
call s:hi('cSpecialCharacter', s:magenta, '', '')
call s:hi('cFormat', s:yellow, '', '')
call s:hi('cNumber', s:magenta, '', '')
call s:hi('cFloat', s:magenta, '', '')
call s:hi('cComment', s:gray, '', 'italic')
call s:hi('cInclude', s:yellow, '', '')
call s:hi('cDefine', s:yellow, '', '')
call s:hi('cPreCondit', s:yellow, '', '')
call s:hi('cppType', s:blue, '', 'italic')
call s:hi('cppStorageClass', s:magenta, '', '')
call s:hi('cppStructure', s:yellow, '', '')
call s:hi('cppFunction', s:yellow, '', '')
call s:hi('cppStatement', s:orange, '', '')
call s:hi('cppOperator', s:orange, '', '')
call s:hi('cppString', s:green, '', '')
call s:hi('cppNumber', s:magenta, '', '')
call s:hi('cppComment', s:gray, '', 'italic')
call s:hi('cppInclude', s:yellow, '', '')

call s:hi('luaKeyword', s:orange, '', '')
call s:hi('luaStatement', s:orange, '', '')
call s:hi('luaConditional', s:orange, '', '')
call s:hi('luaRepeat', s:orange, '', '')
call s:hi('luaOperator', s:orange, '', '')
call s:hi('luaFunction', s:yellow, '', '')
call s:hi('luaFunc', s:yellow, '', '')
call s:hi('luaBuiltin', s:yellow, '', '')
call s:hi('luaString', s:green, '', '')
call s:hi('luaNumber', s:magenta, '', '')
call s:hi('luaComment', s:gray, '', 'italic')

call s:hi('markdownH1', s:orange, '', '')
call s:hi('markdownH2', s:orange, '', '')
call s:hi('markdownH3', s:orange, '', '')
call s:hi('markdownH4', s:orange, '', '')
call s:hi('markdownH5', s:orange, '', '')
call s:hi('markdownH6', s:orange, '', '')
call s:hi('markdownHeadingDelimiter', s:orange, '', '')
call s:hi('markdownBold', s:orange, '', 'bold')
call s:hi('markdownItalic', s:orange, '', 'italic')
call s:hi('markdownBoldItalic', s:orange, '', 'bold,italic')
call s:hi('markdownCode', s:foreground, s:black, '')
call s:hi('markdownCodeBlock', s:foreground, s:black, '')
call s:hi('markdownCodeDelimiter', s:foreground, '', '')
call s:hi('markdownLinkText', s:yellow, '', '')
call s:hi('markdownUrl', s:blue, '', 'underline')
call s:hi('markdownLinkDelimiter', s:foreground, '', '')
call s:hi('markdownListMarker', s:yellow, '', '')
call s:hi('markdownBlockquote', s:yellow, '', '')
call s:hi('markdownRule', s:dark_gray, '', '')
call s:hi('markdownEscape', s:yellow, '', '')
call s:hi('markdownError', s:red, '', '')

call s:hi('jsonKeyword', s:light_gray, '', '')
call s:hi('jsonString', s:green, '', '')
call s:hi('jsonNumber', s:magenta, '', '')
call s:hi('jsonBoolean', s:magenta, '', '')
call s:hi('jsonNull', s:magenta, '', '')
call s:hi('jsonBraces', s:foreground, '', '')
call s:hi('jsonQuote', s:green, '', '')

highlight! link CurSearch IncSearch
highlight! link StatusLineTerm StatusLine
highlight! link StatusLineTermNC StatusLineNC

" Neovim: tree-sitter captures follow Helix's scope names.
if has('nvim')
  call s:hi('@variable', s:light_gray, '', '')
  call s:hi('@variable.parameter', s:light_gray, '', '')
  call s:hi('@variable.builtin', s:light_gray, '', '')
  call s:hi('@variable.other.member', s:light_gray, '', '')
  call s:hi('@constant', s:magenta, '', '')
  call s:hi('@constant.builtin', s:magenta, '', '')
  call s:hi('@constant.macro', s:magenta, '', '')
  call s:hi('@constant.numeric', s:magenta, '', '')
  call s:hi('@constant.character', s:magenta, '', '')
  call s:hi('@constant.character.escape', s:magenta, '', '')
  call s:hi('@string', s:green, '', '')
  call s:hi('@string.regexp', s:orange, '', '')
  call s:hi('@string.escape', s:yellow, '', '')
  call s:hi('@string.special', s:yellow, '', '')
  call s:hi('@string.special.symbol', s:yellow, '', '')
  call s:hi('@string.special.path', s:yellow, '', '')
  call s:hi('@string.special.url', s:yellow, '', '')
  call s:hi('@comment', s:gray, '', 'italic')
  call s:hi('@comment.documentation', s:gray, '', 'italic')
  call s:hi('@comment.error', s:gray, '', 'italic')
  call s:hi('@comment.warning', s:gray, '', 'italic')
  call s:hi('@comment.todo', s:gray, '', 'italic')
  call s:hi('@comment.note', s:gray, '', 'italic')
  call s:hi('@keyword', s:orange, '', '')
  call s:hi('@keyword.control', s:orange, '', '')
  call s:hi('@keyword.control.conditional', s:orange, '', '')
  call s:hi('@keyword.control.repeat', s:orange, '', '')
  call s:hi('@keyword.control.import', s:orange, '', '')
  call s:hi('@keyword.control.return', s:orange, '', '')
  call s:hi('@keyword.control.exception', s:orange, '', '')
  call s:hi('@keyword.storage', s:yellow, '', '')
  call s:hi('@keyword.storage.type', s:yellow, '', '')
  call s:hi('@keyword.storage.modifier', s:magenta, '', '')
  call s:hi('@keyword.directive', s:yellow, '', '')
  call s:hi('@keyword.function', s:orange, '', '')
  call s:hi('@keyword.operator', s:orange, '', '')
  call s:hi('@keyword.import', s:orange, '', '')
  call s:hi('@keyword.return', s:orange, '', '')
  call s:hi('@keyword.exception', s:orange, '', '')
  call s:hi('@operator', s:orange, '', '')
  call s:hi('@function', s:yellow, '', '')
  call s:hi('@function.call', s:yellow, '', '')
  call s:hi('@function.builtin', s:yellow, '', '')
  call s:hi('@function.method', s:yellow, '', '')
  call s:hi('@function.method.call', s:yellow, '', '')
  call s:hi('@function.macro', s:yellow, '', '')
  call s:hi('@constructor', s:magenta, '', '')
  call s:hi('@type', s:blue, '', '')
  call s:hi('@type.builtin', s:blue, '', 'italic')
  call s:hi('@type.definition', s:blue, '', '')
  call s:hi('@type.qualifier', s:magenta, '', '')
  call s:hi('@namespace', s:blue, '', '')
  call s:hi('@module', s:blue, '', '')
  call s:hi('@label', s:orange, '', '')
  call s:hi('@tag', s:blue, '', '')
  call s:hi('@tag.attribute', s:foreground, '', '')
  call s:hi('@tag.delimiter', s:foreground, '', '')
  call s:hi('@attribute', s:foreground, '', '')
  call s:hi('@punctuation', s:foreground, '', '')
  call s:hi('@punctuation.delimiter', s:foreground, '', '')
  call s:hi('@punctuation.bracket', s:foreground, '', '')
  call s:hi('@punctuation.special', s:foreground, '', '')
  call s:hi('@special', s:orange, '', '')
  call s:hi('@markup.heading', s:orange, '', '')
  call s:hi('@markup.strong', s:orange, '', 'bold')
  call s:hi('@markup.italic', s:orange, '', 'italic')
  call s:hi('@markup.strikethrough', '', '', 'strikethrough')
  call s:hi('@markup.link', s:yellow, '', '')
  call s:hi('@markup.link.url', s:blue, '', 'underline')
  call s:hi('@markup.link.label', s:green, '', '')
  call s:hi('@markup.link.text', s:yellow, '', '')
  call s:hi('@markup.raw', s:foreground, s:black, '')
  call s:hi('@markup.raw.block', s:foreground, s:black, '')
  call s:hi('@markup.raw.inline', s:foreground, s:black, '')
  call s:hi('@markup.quote', s:yellow, '', '')
  call s:hi('@markup.list', s:yellow, '', '')
  call s:hi('@diff.plus', s:green, '', '')
  call s:hi('@diff.minus', s:red, '', '')
  call s:hi('@diff.delta', s:yellow, '', '')
  call s:hi('@embedded', s:foreground, '', '')
  call s:hi('@error', s:red, '', '')
  call s:hi('@warning', s:vibrant_orange, '', '')
  call s:hi('@info', s:white, '', '')
  call s:hi('@hint', s:vibrant_yellow, '', '')
  call s:hi('@debug', s:orange, '', '')

  " Older tree-sitter capture names.
  call s:hi('@parameter', s:light_gray, '', '')
  call s:hi('@field', s:light_gray, '', '')
  call s:hi('@property', s:light_gray, '', '')
  call s:hi('@method', s:yellow, '', '')
  call s:hi('@method.call', s:yellow, '', '')
  call s:hi('@conditional', s:orange, '', '')
  call s:hi('@repeat', s:orange, '', '')
  call s:hi('@include', s:yellow, '', '')
  call s:hi('@exception', s:orange, '', '')
  call s:hi('@storageclass', s:yellow, '', '')
  call s:hi('@define', s:yellow, '', '')
  call s:hi('@preproc', s:yellow, '', '')
  call s:hi('@macro', s:yellow, '', '')
  call s:hi('@text', s:foreground, '', '')
  call s:hi('@text.title', s:orange, '', '')
  call s:hi('@text.literal', s:green, '', '')
  call s:hi('@text.uri', s:blue, '', 'underline')
  call s:hi('@text.reference', s:blue, '', '')
  call s:hi('@text.emphasis', s:orange, '', 'italic')
  call s:hi('@text.strong', s:orange, '', 'bold')
  call s:hi('@todo', s:orange, '', 'bold')
  call s:hi('@note', s:gray, '', 'italic')
  call s:hi('@danger', s:red, '', '')

  " LSP diagnostics.
  call s:hi('DiagnosticError', s:red, '', '')
  call s:hi('DiagnosticWarn', s:vibrant_orange, '', '')
  call s:hi('DiagnosticInfo', s:white, '', '')
  call s:hi('DiagnosticHint', s:vibrant_yellow, '', '')
  call s:hi('DiagnosticOk', s:green, '', '')
  call s:undercurl('DiagnosticUnderlineError', s:red)
  call s:undercurl('DiagnosticUnderlineWarn', s:vibrant_orange)
  call s:undercurl('DiagnosticUnderlineInfo', s:white)
  call s:undercurl('DiagnosticUnderlineHint', s:vibrant_yellow)
  call s:undercurl('DiagnosticUnderlineOk', s:green)
  call s:hi('DiagnosticVirtualTextError', s:red, s:black, '')
  call s:hi('DiagnosticVirtualTextWarn', s:vibrant_orange, s:black, '')
  call s:hi('DiagnosticVirtualTextInfo', s:white, s:black, '')
  call s:hi('DiagnosticVirtualTextHint', s:vibrant_yellow, s:black, '')
  call s:hi('DiagnosticVirtualTextOk', s:green, s:black, '')
  call s:hi('DiagnosticUnnecessary', s:gray, '', '')
  call s:hi('DiagnosticDeprecated', '', '', 'strikethrough')
  call s:hi('DiagnosticFloatingError', s:red, s:black, '')
  call s:hi('DiagnosticFloatingWarn', s:vibrant_orange, s:black, '')
  call s:hi('DiagnosticFloatingInfo', s:white, s:black, '')
  call s:hi('DiagnosticFloatingHint', s:vibrant_yellow, s:black, '')
  call s:hi('DiagnosticFloatingOk', s:green, s:black, '')

  highlight! link DiagnosticSignError DiagnosticError
  highlight! link DiagnosticSignWarn DiagnosticWarn
  highlight! link DiagnosticSignInfo DiagnosticInfo
  highlight! link DiagnosticSignHint DiagnosticHint
  highlight! link DiagnosticSignOk DiagnosticOk

  " Inlay hints use the Helix theme's dedicated foreground and background.
  call s:hi('LspInlayHint', s:yellow, s:inlay_bg, '')
endif

" Terminal colors. Helix resolves "white" to the terminal's ANSI white.
let s:ansi = [
      \ s:black, s:red, s:green, s:yellow,
      \ s:blue, s:magenta, s:cyan, s:foreground,
      \ s:gray, s:red, s:green, s:yellow,
      \ s:blue, s:magenta, s:cyan, s:light_gray,
      \ ]
let g:terminal_ansi_colors = s:ansi

if has('nvim')
  for s:i in range(16)
    let g:terminal_color_{s:i} = s:ansi[s:i]
  endfor
  unlet s:i
endif

unlet s:ansi
