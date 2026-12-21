#!/data/data/com.termux/files/usr/bin/env bash
# ~/.config/ranger/scope.sh — versão enxuta revisada em 2026-12-21.
# O original era o scope.sh padrão do ranger: tentava dezenas de
# ferramentas que não existem no Termux a cada preview (atool, unrar,
# pdftotext, w3m, highlight, identify...), gerando atraso e erro.
# Aqui cada ferramenta só é chamada se existir, e a saída tem teto
# de linhas pra preview não travar em arquivo grande.
#
# Códigos de saída do ranger:
# 0 sucesso | 1 sem preview | 2 texto puro | 5 não recarregar
# 6 imagem do cache | 7 imagem direta

set -o noclobber -o noglob -o nounset -o pipefail
IFS=$'\n'

FILE_PATH="${1}"
PV_WIDTH="${2}"
PV_HEIGHT="${3}"
IMAGE_CACHE_PATH="${4}"
PV_IMAGE_ENABLED="${5}"

FILE_EXTENSION="${FILE_PATH##*.}"
FILE_EXTENSION_LOWER="$(printf "%s" "${FILE_EXTENSION}" | tr '[:upper:]' '[:lower:]')"

HIGHLIGHT_SIZE_MAX=262143 # 256KiB
MAX_LINES=200

have() { command -v "$1" >/dev/null 2>&1; }

handle_extension() {
    case "${FILE_EXTENSION_LOWER}" in
        # Arquivos compactados: lista o conteúdo
        zip|jar|war|xpi)
            if have unzip; then unzip -l -- "${FILE_PATH}" | head -n "${MAX_LINES}" && exit 5; fi
            if have bsdtar; then bsdtar --list --file "${FILE_PATH}" | head -n "${MAX_LINES}" && exit 5; fi
            exit 1;;
        tar|tgz|tbz|tbz2|txz|gz|bz2|xz|zst)
            if have bsdtar; then bsdtar --list --file "${FILE_PATH}" | head -n "${MAX_LINES}" && exit 5; fi
            if have tar; then tar --list --file "${FILE_PATH}" 2>/dev/null | head -n "${MAX_LINES}" && exit 5; fi
            exit 1;;
        rar)
            if have unrar; then unrar lt -p- -- "${FILE_PATH}" | head -n "${MAX_LINES}" && exit 5; fi
            exit 1;;
        7z)
            if have 7z; then 7z l -p -- "${FILE_PATH}" | head -n "${MAX_LINES}" && exit 5; fi
            exit 1;;

        # PDF como texto
        pdf)
            if have pdftotext; then
                pdftotext -l 10 -nopgbrk -q -- "${FILE_PATH}" - | fmt -w "${PV_WIDTH}" | head -n "${MAX_LINES}" && exit 5
            fi
            if have exiftool; then exiftool "${FILE_PATH}" && exit 5; fi
            exit 1;;

        # JSON formatado e colorido
        json|jsonc)
            if have jq; then jq --color-output . "${FILE_PATH}" 2>/dev/null | head -n "${MAX_LINES}" && exit 5; fi
            if have python3; then python3 -m json.tool -- "${FILE_PATH}" 2>/dev/null | head -n "${MAX_LINES}" && exit 5; fi
            ;;

        # HTML como texto
        htm|html|xhtml)
            if have pandoc; then pandoc -s -t markdown -- "${FILE_PATH}" | head -n "${MAX_LINES}" && exit 5; fi
            if have w3m; then w3m -dump "${FILE_PATH}" | head -n "${MAX_LINES}" && exit 5; fi
            ;;
    esac
}

handle_image() {
    local mimetype="${1}"
    case "${mimetype}" in
        image/*)
            # Corrige orientação EXIF só se as ferramentas existirem.
            if have identify && have convert; then
                local orientation
                orientation="$(identify -format '%[EXIF:Orientation]\n' -- "${FILE_PATH}" 2>/dev/null)"
                if [[ -n "${orientation}" && "${orientation}" != 1 ]]; then
                    convert -- "${FILE_PATH}" -auto-orient "${IMAGE_CACHE_PATH}" && exit 6
                fi
            fi
            exit 7;;
    esac
}

handle_mime() {
    local mimetype="${1}"
    case "${mimetype}" in
        text/* | */xml)
            if [[ "$(stat --printf='%s' -- "${FILE_PATH}")" -gt "${HIGHLIGHT_SIZE_MAX}" ]]; then
                exit 2
            fi
            # bat primeiro: é o que você provavelmente já tem.
            if have bat; then
                env COLORTERM=8bit bat --color=always --style="plain" \
                    --line-range ":${MAX_LINES}" -- "${FILE_PATH}" && exit 5
            fi
            if have highlight; then
                highlight --out-format=xterm256 --force -- "${FILE_PATH}" | head -n "${MAX_LINES}" && exit 5
            fi
            if have pygmentize; then
                pygmentize -f terminal256 -O "style=autumn" -- "${FILE_PATH}" | head -n "${MAX_LINES}" && exit 5
            fi
            exit 2;;

        image/* | video/* | audio/*)
            if have mediainfo; then mediainfo "${FILE_PATH}" && exit 5; fi
            if have exiftool; then exiftool "${FILE_PATH}" && exit 5; fi
            exit 1;;
    esac
}

handle_fallback() {
    echo '----- File Type Classification -----' \
        && file --dereference --brief -- "${FILE_PATH}" && exit 5
    exit 1
}

MIMETYPE="$(file --dereference --brief --mime-type -- "${FILE_PATH}")"
if [[ "${PV_IMAGE_ENABLED}" == 'True' ]]; then
    handle_image "${MIMETYPE}"
fi
handle_extension
handle_mime "${MIMETYPE}"
handle_fallback

exit 1
