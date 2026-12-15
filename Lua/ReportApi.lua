local json = require("Util/Json/dkjson")
local ReportApi = {}
local DOMESTIC_URL = "https://fansclub.happyelements.com/kefu/silver/report.php"
local OVERSEAS_URL = "https://cs.elementagames.com/kefu/silver/report.php"
local CONTENT_TYPE = "application/x-www-form-urlencoded"
local HTTP_TIMEOUT_SECONDS = 30
local REPORT_CONFIG = {
  Domestic = {
    AppId = "7651",
    AppSecret = "3430a29cfad7f2f8a5cfafb451c6d8a2"
  },
  Overseas = {
    AppId = "7652",
    AppSecret = "ae0f7c5e7d6942a8223c4604030f16ed"
  }
}
local REQUIRED_FIELDS = {
  "ts",
  "uid",
  "name",
  "level",
  "target_uid",
  "target_name",
  "target_level",
  "target_pf",
  "report_type",
  "report_reasons",
  "content"
}
local INPUT_FIELDS = {
  "ts",
  "uid",
  "name",
  "level",
  "target_uid",
  "target_name",
  "target_level",
  "target_pf",
  "report_type",
  "report_reasons",
  "content",
  "sdk_channel_uid",
  "chat_logs",
  "signature",
  "lang",
  "vip",
  "udid",
  "os",
  "osver",
  "model",
  "mac",
  "uuid",
  "pf",
  "ver",
  "pt",
  "lt",
  "uver",
  "silver",
  "gold",
  "ct",
  "network",
  "roleid"
}
local SIGNED_FIELDS = {"app"}
for _, FieldName in ipairs(INPUT_FIELDS) do
  SIGNED_FIELDS[#SIGNED_FIELDS + 1] = FieldName
end
table.sort(SIGNED_FIELDS)

local function IsEmpty(Value)
  return nil == Value or "" == Value
end

local function NormalizeScalar(Value)
  local ValueType = type(Value)
  if "string" == ValueType then
    return Value
  elseif "number" == ValueType then
    return tostring(Value)
  elseif "boolean" == ValueType then
    return Value and "1" or "0"
  end
  return nil
end

local function UrlEncode(Value)
  local EncodedValue = tostring(Value):gsub("([^A-Za-z0-9%-_%.~])", function(Char)
    if " " == Char then
      return "+"
    end
    return string.format("%%%02X", string.byte(Char))
  end)
  return EncodedValue
end

ReportApi.UrlEncode = UrlEncode

local function BuildSignedRequestBody(Params, AppSecret)
  local SignParts = {}
  local BodyParts = {}
  for _, Key in ipairs(SIGNED_FIELDS) do
    if nil ~= Params[Key] then
      SignParts[#SignParts + 1] = Key .. "=" .. Params[Key]
      BodyParts[#BodyParts + 1] = UrlEncode(Key) .. "=" .. UrlEncode(Params[Key])
    end
  end
  local SignSource = table.concat(SignParts, "&") .. "&appsecret=" .. AppSecret
  local Sign = string.upper(UE.USPGameLuaFunctionLibrary.GetMD5StringUTF8(SignSource))
  BodyParts[#BodyParts + 1] = "sign=" .. UrlEncode(Sign)
  return table.concat(BodyParts, "&")
end

local function GetRequestConfig()
  local IsCNRegion = _SP.CPPUtil.IsCNRegion()
  local Config = IsCNRegion and REPORT_CONFIG.Domestic or REPORT_CONFIG.Overseas
  if type(Config.AppId) ~= "string" or Config.AppId == "" then
    return nil, nil, nil, "report API AppId is not configured"
  end
  if "string" ~= type(Config.AppSecret) or "" == Config.AppSecret then
    return nil, nil, nil, "report API AppSecret is not configured"
  end
  return Config.AppId, Config.AppSecret, IsCNRegion and DOMESTIC_URL or OVERSEAS_URL
end

local function InvokeCallback(Callback, Succeeded, Response, ErrorMessage)
  local CallbackSucceeded, CallbackError = pcall(Callback, Succeeded, Response, ErrorMessage)
  if not CallbackSucceeded then
    _SP.Logger.LogError("[HESDKExt] SubmitReport callback failed: " .. tostring(CallbackError))
  end
end

local function Fail(Callback, ErrorMessage)
  InvokeCallback(Callback, false, nil, ErrorMessage)
  return nil, ErrorMessage
end

local function BuildRequestParams(InputParams)
  if type(InputParams.report_reasons) ~= "string" or InputParams.report_reasons == "" then
    return nil, "report_reasons must be a non-empty JSON array string"
  end
  if not IsEmpty(InputParams.chat_logs) and "string" ~= type(InputParams.chat_logs) then
    return nil, "chat_logs must be a string"
  end
  local Params = {}
  for _, FieldName in ipairs(INPUT_FIELDS) do
    local InputValue = InputParams[FieldName]
    if not IsEmpty(InputValue) then
      local Value = NormalizeScalar(InputValue)
      if nil == Value then
        return nil, "player report parameter must be a scalar value: " .. FieldName
      end
      Params[FieldName] = Value
    end
  end
  for _, FieldName in ipairs(REQUIRED_FIELDS) do
    if IsEmpty(Params[FieldName]) then
      return nil, "missing required player report parameter: " .. FieldName
    end
  end
  return Params
end

local function DecodeResponse(ResponseBody)
  if type(ResponseBody) ~= "string" or "" == ResponseBody then
    return nil, "report service returned an empty response"
  end
  local Response, _, DecodeError = json.decode(ResponseBody, 1, nil)
  if nil ~= DecodeError or type(Response) ~= "table" then
    return nil, "failed to decode report response: " .. tostring(DecodeError)
  end
  if nil == tonumber(Response.code) then
    return nil, "report service response is missing a valid code"
  end
  return Response
end

function ReportApi.SubmitReport(InputParams, Callback)
  if type(Callback) ~= "function" then
    return nil, "Callback must be a function"
  end
  if type(InputParams) ~= "table" then
    return Fail(Callback, "Params must be a table")
  end
  local Params, ParamsError = BuildRequestParams(InputParams)
  if nil == Params then
    return Fail(Callback, ParamsError)
  end
  local AppId, AppSecret, RequestUrl, ConfigError = GetRequestConfig()
  if nil == AppId then
    return Fail(Callback, ConfigError)
  end
  Params.app = AppId
  local HttpHelper = UE.USPHttpHelper.GetInst()
  if nil == HttpHelper then
    return Fail(Callback, "HTTP helper is unavailable")
  end
  local RequestId = HttpHelper:HttpPostBinary_CPP(RequestUrl, BuildSignedRequestBody(Params, AppSecret), function(ResponseBody, TransportSucceeded, _)
    if not TransportSucceeded then
      InvokeCallback(Callback, false, nil, "report request failed")
      return
    end
    local Response, DecodeError = DecodeResponse(ResponseBody)
    if nil == Response then
      InvokeCallback(Callback, false, nil, DecodeError)
      return
    end
    local ResponseCode = tonumber(Response.code)
    if 0 ~= ResponseCode then
      local ErrorMessage = Response.result or "service returned code " .. tostring(ResponseCode)
      InvokeCallback(Callback, false, Response, ErrorMessage)
      return
    end
    InvokeCallback(Callback, true, Response, nil)
  end, "", "", CONTENT_TYPE, HTTP_TIMEOUT_SECONDS)
  if nil == RequestId or 0 == RequestId then
    return Fail(Callback, "failed to start report request")
  end
  _SP.Logger.Log("[HESDKExt] SubmitReport request started")
  return RequestId
end

return ReportApi
