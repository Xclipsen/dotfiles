#!/bin/sh

URL='https://api.open-meteo.com/v1/forecast?latitude=52.0864&longitude=8.7443&current=temperature_2m,apparent_temperature,relative_humidity_2m,precipitation,weather_code,wind_speed_10m,is_day&timezone=auto'
WEATHER="$(curl -fsS "$URL")" || {
  if [ "$1" = "--notify" ]; then
    notify-send 'Weather' 'Weather data unavailable'
  else
    printf '{"text":"󰖐 --°C","tooltip":"Weather data unavailable"}\n'
  fi
  exit 0
}

TEMP="$(printf '%s' "$WEATHER" | jq -r '.current.temperature_2m | round | tostring + "°C"')"
FEELS_LIKE="$(printf '%s' "$WEATHER" | jq -r '.current.apparent_temperature | round | tostring + "°C"')"
HUMIDITY="$(printf '%s' "$WEATHER" | jq -r '.current.relative_humidity_2m | tostring + "%"')"
PRECIPITATION="$(printf '%s' "$WEATHER" | jq -r '.current.precipitation | tostring + " mm"')"
WIND="$(printf '%s' "$WEATHER" | jq -r '.current.wind_speed_10m | round | tostring + " km/h"')"
CODE="$(printf '%s' "$WEATHER" | jq -r '.current.weather_code')"
IS_DAY="$(printf '%s' "$WEATHER" | jq -r '.current.is_day')"
TIME="$(printf '%s' "$WEATHER" | jq -r '.current.time')"

case "$CODE" in
  0)
    if [ "$IS_DAY" = "1" ]; then
      ICON='󰖙'
    else
      ICON='󰖔'
    fi
    DESCRIPTION='Clear'
    ;;
  1|2)
    if [ "$IS_DAY" = "1" ]; then
      ICON='󰖕'
    else
      ICON='󰼱'
    fi
    DESCRIPTION='Partly cloudy'
    ;;
  3)
    ICON='󰖐'
    DESCRIPTION='Overcast'
    ;;
  45|48)
    ICON='󰖑'
    DESCRIPTION='Fog'
    ;;
  51|53|55|56|57|61|63|65|66|67|80|81|82)
    ICON='󰖗'
    DESCRIPTION='Rain'
    ;;
  71|73|75|77|85|86)
    ICON='󰖘'
    DESCRIPTION='Snow'
    ;;
  95|96|99)
    ICON='󰖓'
    DESCRIPTION='Thunderstorm'
    ;;
  *)
    ICON='󰖐'
    DESCRIPTION='Unknown'
    ;;
esac

TOOLTIP=$(printf 'Bad Salzuflen\n%s\nTemperature: %s\nFeels like: %s\nWind: %s\nHumidity: %s\nPrecipitation: %s\nUpdated: %s' \
  "$DESCRIPTION" "$TEMP" "$FEELS_LIKE" "$WIND" "$HUMIDITY" "$PRECIPITATION" "$TIME")

if [ "$1" = "--notify" ]; then
  notify-send 'Weather in Bad Salzuflen' "$TOOLTIP"
else
  jq -cn --arg text "$ICON $TEMP" --arg tooltip "$TOOLTIP" '{text: $text, tooltip: $tooltip}'
fi
