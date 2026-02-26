local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local POST_API_URL = "https://brainpro-finder.vercel.app/"
local FETCH_API_URL = "https://web-production-96fee.up.railway.app/latest"

local WEBHOOK_URL = "https://discord.com/api/webhooks/1426891994491256953/i3Uo98cTlm0cR_JXiXPxAAkndqsK-lVVu8pOr58nhrk5G7GyH9ucFB7_JdP4x6Lv0YCW"

local httpRequest = http_request or request or syn.request or function(o)
    if o.Method == "GET" then
        return { Body = game:HttpGet(o.Url) }
    else
        return { 
            Body = game:HttpPost(o.Url, o.Body, Enum.HttpContentType.ApplicationJson)
        }
    end
end

local previousResponse = ""
local lastJobId = nil

local currentName = "nil"
local currentPlayers = "nil"
local currentSpeed = "nil"

local function postToApi(jobId)
    local payload = HttpService:JSONEncode({
        brainrot = tostring(currentName),
        value = tostring(currentSpeed),
        players = tostring(currentPlayers),
        jobid = jobId
    })

    pcall(function()
        httpRequest({
            Url = POST_API_URL .. "ski_",
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json",
                ["JayJay"] = "Tuff123"
            },
            Body = payload
        })
    end)
end

local function sendWebhook(jobId)

    local joinLink =
        "https://chillihub1.github.io/chillihub-joiner/?placeId=109983668079237&gameInstanceId=" 
        .. jobId

    local embed = {
        ["title"] = "brainrot found",
        ["color"] = 0x000000, 
        ["fields"] = {
            {
                ["name"] = "brainrot",
                ["value"] = tostring(currentName),
                ["inline"] = false
            },
            {
                ["name"] = "value",
                ["value"] = tostring(currentSpeed) .. " m/s",
                ["inline"] = true
            },
            {
                ["name"] = "players",
                ["value"] = tostring(currentPlayers),
                ["inline"] = true
            },
            {
                ["name"] = "job id",
                ["value"] = tostring(jobId),
                ["inline"] = false
            },
            {
                ["name"] = "join link",
                ["value"] = "[click me](" .. joinLink .. ")",
                ["inline"] = false
            }
        }
    }

    local payload = HttpService:JSONEncode({
        embeds = { embed }
    })

    pcall(function()
        httpRequest({
            Url = WEBHOOK_URL,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json"
            },
            Body = payload
        })
    end)
end

local originalTeleport
originalTeleport = hookfunction(
    TeleportService.TeleportToPlaceInstance,
    function(self, placeId, jobId, player, spawnName)

        jobId = tostring(jobId)

        if jobId == lastJobId then
            return nil
        end

        lastJobId = jobId

        print("----------")
        print("brainrot : " .. tostring(currentName))
        print("value : " .. tostring(currentSpeed))
        print("decoded jobid : " .. jobId)
        print("player count : " .. tostring(currentPlayers))
        print("----------")

        postToApi(jobId)
        sendWebhook(jobId)

        return nil
    end
)

task.spawn(function()
    while true do

        local ok, result = pcall(function()
            return httpRequest({
                Url = FETCH_API_URL,
                Method = "GET"
            })
        end)

        if ok and result and result.Body and result.Body ~= previousResponse then

            previousResponse = result.Body

            local success, data = pcall(function()
                return HttpService:JSONDecode(result.Body)
            end)

            if success and type(data) == "table" then

                currentName = tostring(data.name or "nil")
                currentSpeed = tostring(data.ms or "nil")
                currentPlayers = tostring(data.players or "nil")

            end
        end

        task.wait(0.1)

    end
end)
