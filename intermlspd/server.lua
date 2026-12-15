local cooldown = {}
local MAX_URL_LENGTH = 100

local function notify(player, severity, message)
    TriggerClientEvent('notify', player, severity, 'LSPD', message, 4000)
end

local function isDocumentLink(value)
    if type(value) ~= 'string' or #value > MAX_URL_LENGTH then return false end
    local id, suffix = value:match('^https://docs%.google%.com/document/d/([%w_-]+)(.*)$')
    return id ~= nil and (suffix == '' or suffix:match('^[/#?]') ~= nil)
        and not value:find('[%s<>"`]')
end

RegisterNetEvent('nakesh:send', function(link)
    local player = source
    local name = GetPlayerName(player)
    if not name then return end

    local now = GetGameTimer()
    if cooldown[player] and now - cooldown[player] < 5000 then
        return
    end
    cooldown[player] = now

    if not isDocumentLink(link) then
        notify(player, 4, 'Bitte sende einen gültigen Google-Docs-Link (maximal 100 Zeichen).')
        return
    end

    local webhook = GetConvar('intermlspd_webhook', '')
    if webhook == '' then
        print('[intermlspd] Missing server convar intermlspd_webhook.')
        notify(player, 4, 'Die Bewerbung konnte nicht zugestellt werden.')
        return
    end

    local payload = {
        allowed_mentions = { parse = {} },
        embeds = {{
            title = 'Polizei-Bewerbung',
            description = link,
            color = 2847426,
            fields = {{ name = 'Spielername', value = name }},
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ')
        }}
    }
    PerformHttpRequest(webhook, function(status)
        if GetPlayerName(player) ~= name then return end
        if type(status) == "number" and status >= 200 and status < 300 then
            notify(player, 1, 'Deine Bewerbung wurde erfolgreich abgeschickt!')
        else
            print(('[intermlspd] Discord returned HTTP %s.'):format(tostring(status)))
            notify(player, 4, 'Die Bewerbung konnte nicht zugestellt werden.')
        end
    end, 'POST', json.encode(payload), { ['Content-Type'] = 'application/json' })
end)

AddEventHandler('playerDropped', function()
    cooldown[source] = nil
end)
