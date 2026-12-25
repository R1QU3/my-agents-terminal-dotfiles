#!/bin/sh
# Statusline do Claude Code, uma seção por linha (cores do Vesper):
#   Projeto (pasta · branch · modelo), Contexto, Limite 5h e Limite semanal.
# Seção sem dado não aparece.
# Dentro do Orca, repassa tudo pro script dele, que alimenta o app e não imprime nada.
orca="$HOME/.orca/agent-hooks/claude-statusline.sh"
if [ -n "${ORCA_PANE_KEY-}${ORCA_AGENT_PANE-}" ] && [ -x "$orca" ]; then
  exec /bin/sh "$orca"
fi

# O JSON não traz o limite de compactação. used_percentage é o total sobre a janela de
# auto-compact, arredondado, então a janela sai daí: 400K (padrão), a do modelo, ou uma
# estimativa (marcada com ~) quando há um /autocompact personalizado.
# A compactação roda 33K antes do fim da janela (367K em 400K, 967K em 1M).
fields=$(/usr/bin/jq -r '
  .workspace.current_dir,
  .model.display_name,
  (.context_window as $c
    | ($c.total_input_tokens // 0) as $t
    | $c.used_percentage as $p
    | if $p == null or $p <= 0 or $t <= 0 then "", "", "", "", ""
      else
        ([400000, $c.context_window_size]
          | map(select(. != null and (($t * 100 / . - $p) | fabs) <= 0.51))
          | first) as $known
        | (($known // ($t * 100 / $p)) - 33000) as $limit
        | (if $known then "" else "~" end),
          ($t / 1000 | round),
          ($limit / 1000 | round),
          ([$limit - $t, 0] | max / 1000 | round),
          ([$t * 100 / $limit, 100] | min | floor)
      end),
  # Limites do plano: cada janela só vem no JSON quando está ativa.
  (.rate_limits.five_hour, .rate_limits.seven_day
    | if .used_percentage == null or .resets_at == null then "", ""
      else (.used_percentage | floor), (.resets_at | floor) end)
') || { echo "statusline: falha ao ler dados com jq"; exit 1; }

{
  IFS= read -r dir; IFS= read -r model
  IFS= read -r approx; IFS= read -r used; IFS= read -r limit; IFS= read -r left; IFS= read -r ctx
  IFS= read -r h5; IFS= read -r h5_reset; IFS= read -r week; IFS= read -r week_reset
} <<EOF
$fields
EOF

branch=$(git -C "$dir" symbolic-ref --quiet --short HEAD 2>/dev/null ||
  git -C "$dir" rev-parse --short HEAD 2>/dev/null)

esc=$(printf '\033')
reset="${esc}[0m"
bold="${esc}[1m"
plain="${esc}[22m"
label="${esc}[38;2;160;160;160m"
track="${esc}[38;2;80;80;80m"
white="${esc}[38;2;255;255;255m"
mint="${esc}[38;2;153;255;228m"
peach="${esc}[38;2;255;199;153m"
red="${esc}[38;2;255;128;128m"
sep="${plain}${label}  ·  "

# Rótulos alinhados em coluna. O reset inicial descarta qualquer estilo herdado.
print_section() {
  printf '%s%s%-14s  %s%s\n' "$reset" "$label" "$1" "$2" "$reset"
}

# Cor conforme o uso: menta, pêssego a partir de 60%, vermelho a partir de 80%.
pick_color() {
  color=$mint
  [ "$1" -ge 60 ] && color=$peach
  [ "$1" -ge 80 ] && color=$red
}

# Barra de 10 blocos + porcentagem, na cor do uso.
make_gauge() {
  pick_color "$1"
  filled=$((($1 + 5) / 10))
  [ "$filled" -gt 10 ] && filled=10
  on="" off="" n=0
  while [ "$n" -lt 10 ]; do
    if [ "$n" -lt "$filled" ]; then on="${on}━"; else off="${off}━"; fi
    n=$((n + 1))
  done
  gauge="${bold}${color}${on}${plain}${track}${off}  ${bold}${color}$(printf '%3d' "$1")%"
}

# Epoch -> "14h", "14h30" ou, se não for hoje, "dom 14h".
format_reset() {
  when=$(/bin/date -r "$1" '+%Hh%M')
  when=${when%00}
  if [ "$(/bin/date -r "$1" +%F)" != "$(/bin/date +%F)" ]; then
    case $(/bin/date -r "$1" +%u) in
      1) day=seg ;; 2) day=ter ;; 3) day=qua ;; 4) day=qui ;; 5) day=sex ;; 6) day=sáb ;; 7) day=dom ;;
    esac
    when="$day $when"
  fi
}

if [ "$dir" = "$HOME" ]; then name="~"; else name=${dir##*/}; fi
line="${bold}${peach}${name}"
[ -n "$branch" ] && line="${line}${sep}${bold}${mint}${branch}"
print_section "Projeto" "${line}${sep}${bold}${white}${model}"

if [ -n "$ctx" ]; then
  make_gauge "$ctx"
  if [ "$left" -gt 0 ]; then
    status="compacta em ${bold}${white}${approx}${left}k"
  else
    status="${bold}${red}compactando em breve"
  fi
  print_section "Contexto" "${gauge}${sep}${bold}${white}${used}k${plain}${label} de ${approx}${limit}k${sep}${status}"
fi

if [ -n "$h5" ]; then
  make_gauge "$h5"
  format_reset "$h5_reset"
  print_section "Limite 5h" "${gauge}${sep}reseta ${bold}${white}${when}"
fi

if [ -n "$week" ]; then
  make_gauge "$week"
  format_reset "$week_reset"
  print_section "Limite semanal" "${gauge}${sep}reseta ${bold}${white}${when}"
fi
