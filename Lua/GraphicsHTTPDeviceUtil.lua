local GraphicsHTTPDeviceUtil = {}
local json = require("Util/Json/dkjson")
local TARGET_TABLE = "C_GraphicsSetting"
local MAX_SAMPLES = 3

local function AddSample(samples, text)
  if #samples < MAX_SAMPLES then
    samples[#samples + 1] = text
  end
end

local function BuildRow(item, fields)
  if type(item) ~= "table" then
    return nil, nil, "\232\161\140\228\184\141\230\152\175\232\161\168\230\160\188"
  end
  local id = tonumber(item.ID)
  if nil == id then
    return nil, nil, string.format("ID \230\151\160\230\179\149\229\189\146\228\184\128\228\184\186\230\149\176\229\173\151\239\188\136%s\239\188\137", tostring(item.ID))
  end
  local row = {}
  if type(fields) == "table" then
    for _, name in ipairs(fields) do
      row[name] = item[name]
    end
  else
    for k, v in pairs(item) do
      row[k] = v
    end
  end
  row.ID = id
  return id, row, nil
end

local function CountFieldIssues(item, fields, fieldLookup, prior)
  local unknown = 0
  for name in pairs(item) do
    if nil == fieldLookup[name] then
      unknown = unknown + 1
    end
  end
  local lost = 0
  if nil ~= prior then
    for _, name in ipairs(fields) do
      if nil == item[name] and nil ~= prior[name] then
        lost = lost + 1
      end
    end
  end
  return unknown, lost
end

local function EmptyInfo(source, base)
  local info = {
    source = source,
    detail = nil,
    local_count = 0,
    remote_count = 0,
    replaced = 0,
    added = 0,
    bad = 0,
    warn = 0,
    samples = {}
  }
  if nil ~= base then
    for _ in pairs(base) do
      info.local_count = info.local_count + 1
    end
  end
  return info
end

local function LogResult(info)
  if info.source == "remote" then
    _SP.Logger.LogFormat("[GraphicsHTTPDeviceUtil] \232\191\156\231\171\175\231\148\187\232\180\168\232\174\190\229\164\135\232\161\168\229\144\136\229\185\182\229\174\140\230\136\144\239\188\154\230\156\172\229\156\176 %d \232\161\140 / \232\191\156\231\171\175 %d \232\161\140 / \232\166\134\231\155\150 %d / \230\150\176\229\162\158 %d / \229\157\143\232\161\140 %d / \232\173\166\229\145\138 %d", info.local_count, info.remote_count, info.replaced, info.added, info.bad, info.warn)
    for _, sample in ipairs(info.samples) do
      _SP.Logger.LogWarn("[GraphicsHTTPDeviceUtil] %s", sample)
    end
    return
  end
  if info.source == "empty" then
    _SP.Logger.LogWarn("[GraphicsHTTPDeviceUtil] \232\191\156\231\171\175\231\148\187\232\180\168\232\174\190\229\164\135\230\149\176\230\141\174\228\184\186\231\169\186\239\188\140\230\156\172\230\172\161\230\178\191\231\148\168\229\140\133\229\134\133\232\161\168\239\188\136\230\156\172\229\156\176 %d \232\161\140\239\188\137\227\128\130" .. "\231\169\186\229\128\188\230\157\165\230\186\144\228\184\141\229\143\175\229\136\164\229\174\154\226\128\148\226\128\148\229\143\175\232\131\189\230\152\175\232\175\183\230\177\130\229\176\154\230\156\170\232\191\148\229\155\158\227\128\129\230\156\141\229\138\161\231\171\175\230\151\160\233\133\141\231\189\174\239\188\140\230\136\150\232\142\183\229\143\150\229\164\177\232\180\165\239\188\140\230\156\172\232\161\140\228\184\141\230\158\132\230\136\144\227\128\140\230\156\141\229\138\161\231\171\175\230\151\160\233\133\141\231\189\174\227\128\141\231\154\132\231\187\147\232\174\186\227\128\130", info.local_count)
    return
  end
  if info.source == "no_base" then
    _SP.Logger.LogWarn("[GraphicsHTTPDeviceUtil] \229\140\133\229\134\133\231\148\187\232\180\168\232\174\190\229\164\135\232\161\168\228\184\141\229\143\175\231\148\168\239\188\140\232\183\179\232\191\135\232\191\156\231\171\175\229\144\136\229\185\182")
    return
  end
  if info.source == "no_gi" or info.source == "no_api" then
    _SP.Logger.LogWarn("[GraphicsHTTPDeviceUtil] \232\191\156\231\171\175\231\148\187\232\180\168\232\174\190\229\164\135\230\142\165\229\143\163\228\184\141\229\143\175\231\148\168\239\188\136%s\239\188\137\239\188\140\230\156\172\230\172\161\230\178\191\231\148\168\229\140\133\229\134\133\232\161\168\239\188\136\230\156\172\229\156\176 %d \232\161\140\239\188\137", info.source, info.local_count)
    return
  end
  _SP.Logger.LogError("[GraphicsHTTPDeviceUtil] \232\191\156\231\171\175\231\148\187\232\180\168\232\174\190\229\164\135\230\149\176\230\141\174\228\184\141\229\143\175\232\167\163\230\158\144\239\188\136%s\239\188\137\239\188\154%s\227\128\130\230\156\172\230\172\161\230\178\191\231\148\168\229\140\133\229\134\133\232\161\168\227\128\130", info.source, tostring(info.detail))
end

local function GetRemoteJson()
  local gi = _SP.OwningGameInstance
  if nil == gi then
    return nil, "no_gi"
  end
  local fn = gi.GetQualityDeviceConfigJson
  if type(fn) ~= "function" then
    return nil, "no_api"
  end
  local called, json = pcall(fn, gi)
  if not called then
    return nil, "no_api"
  end
  return json
end

function GraphicsHTTPDeviceUtil.GetFields()
  local dm = _SP.DataManager
  if nil == dm or nil == dm.DBConfig or nil == dm.DBConfig.TableType then
    return nil
  end
  local config = dm.DBConfig[dm.DBConfig.TableType[TARGET_TABLE]]
  if nil == config or type(config.proto) ~= "table" then
    return nil
  end
  local fields = {}
  for name in pairs(config.proto) do
    fields[#fields + 1] = name
  end
  table.sort(fields)
  return fields
end

function GraphicsHTTPDeviceUtil.Merge(base, rawJson, fields)
  if nil == base then
    return base, EmptyInfo("no_base", base)
  end
  if nil == rawJson or "" == rawJson then
    return base, EmptyInfo("empty", base)
  end
  local info = EmptyInfo("remote", base)
  local decoded, data, _, decodeErr = pcall(json.decode, rawJson)
  if not decoded then
    info.source = "decode_failed"
    info.detail = tostring(data)
    return base, info
  end
  if type(data) ~= "table" then
    info.source = "decode_failed"
    info.detail = string.format("decode \232\191\148\229\155\158 %s\239\188\136%s\239\188\137", type(data), tostring(decodeErr))
    return base, info
  end
  if "table" ~= type(data.items) then
    info.source = "bad_root"
    info.detail = string.format("root is a table, but items is %s", type(data.items))
    return base, info
  end
  if 0 == #data.items and nil ~= next(data.items) then
    info.source = "bad_root"
    info.detail = "items is not an array"
    return base, info
  end
  info.remote_count = #data.items
  local merged = {}
  for id, row in pairs(base) do
    merged[id] = row
  end
  local fieldLookup
  if type(fields) == "table" then
    fieldLookup = {}
    for _, name in ipairs(fields) do
      fieldLookup[name] = true
    end
  end
  for _, item in ipairs(data.items) do
    local id, row, reason = BuildRow(item, fields)
    if nil == row then
      info.bad = info.bad + 1
      AddSample(info.samples, string.format("\229\157\143\232\161\140\228\184\162\229\188\131\239\188\154%s", tostring(reason)))
    else
      local prior = merged[id]
      if nil ~= prior then
        info.replaced = info.replaced + 1
      else
        info.added = info.added + 1
      end
      merged[id] = row
      if nil ~= fieldLookup then
        local unknown, lost = CountFieldIssues(item, fields, fieldLookup, prior)
        if unknown > 0 or lost > 0 then
          info.warn = info.warn + 1
          AddSample(info.samples, string.format("ID=%s \229\173\151\230\174\181\229\188\130\229\184\184\239\188\154proto \229\164\150\229\136\151 %d \228\184\170\227\128\129\230\138\185\230\142\137\229\142\159\230\156\137\229\128\188 %d \228\184\170", tostring(id), unknown, lost))
        end
      end
    end
  end
  return merged, info
end

function GraphicsHTTPDeviceUtil.Apply(base)
  local rawJson, failure = GetRemoteJson()
  if nil ~= failure then
    local info = EmptyInfo(failure, base)
    LogResult(info)
    return base, info
  end
  local merged, info = GraphicsHTTPDeviceUtil.Merge(base, rawJson, GraphicsHTTPDeviceUtil.GetFields())
  if info.source == "remote" and info.replaced + info.added > 0 then
    merged = _SP.DataManager.MakeDeepConst(merged)
  else
    merged = base
  end
  LogResult(info)
  return merged, info
end

return GraphicsHTTPDeviceUtil
