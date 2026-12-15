local HotUpdateZipInfo = {}
local Utils = require("StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/ModuleSystem/HotUpdateUtils")
HotUpdateZipInfo.ListField = "zipinfo"

local function GetMemberName(member)
  if type(member) == "string" then
    return member
  end
  if type(member) == "table" then
    return member.filename or member.pak_name
  end
  return nil
end

local function StripExtension(fileName)
  return (fileName:gsub("%.[^%.]*$", ""))
end

local function GetChunkKey(pakInfo)
  return tostring(pakInfo.languageTag) .. "::" .. StripExtension(pakInfo.filename)
end

function HotUpdateZipInfo.ParseMembership(zipInfoList)
  if type(zipInfoList) ~= "table" then
    return nil, "zip list is nil"
  end
  local zipDirByPakName = {}
  local zipDirsLower = {}
  for _, entry in pairs(zipInfoList) do
    if type(entry) ~= "table" then
      return nil, "invalid zip entry"
    end
    local zipName = entry.zip_name
    if type(zipName) ~= "string" or zipName:sub(-4):lower() ~= ".zip" or zipName:find("[<>:\"/\\|%?%*%c]") then
      return nil, "invalid zip filename: " .. tostring(zipName)
    end
    local zipDir = StripExtension(zipName)
    if "" == zipDir or zipDir:sub(-1) == "." or zipDir:sub(-1) == " " then
      return nil, "invalid zip dir name: " .. zipName
    end
    if zipDirsLower[zipDir:lower()] then
      return nil, "repeated zip dir name: " .. zipName
    end
    zipDirsLower[zipDir:lower()] = true
    if "string" ~= type(entry.path) or "" == entry.path then
      return nil, "zip path is empty: " .. zipName
    end
    if tonumber(entry.size) == nil or tonumber(entry.size) <= 0 then
      return nil, "invalid zip size: " .. zipName
    end
    if "string" ~= type(entry.full_md5) or "" == entry.full_md5 then
      return nil, "zip full_md5 is empty: " .. zipName
    end
    if "table" ~= type(entry.paks) or nil == next(entry.paks) then
      return nil, "zip has no paks: " .. zipName
    end
    for _, member in pairs(entry.paks) do
      local pakName = GetMemberName(member)
      if type(pakName) ~= "string" or "" == pakName or pakName:find("[/\\]") then
        return nil, string.format("zip %s has invalid member: %s", zipName, tostring(pakName))
      end
      if nil ~= zipDirByPakName[pakName] then
        return nil, string.format("pak %s listed more than once (zip %s)", pakName, zipName)
      end
      zipDirByPakName[pakName] = zipDir
    end
  end
  return zipDirByPakName
end

function HotUpdateZipInfo.GetDownloadGroup(pakInfo, multiLanguage)
  local tagInfo = pakInfo.languageTag and multiLanguage.TagMap[pakInfo.languageTag]
  if nil == tagInfo then
    return "Default"
  end
  if tagInfo.type == "Text" or tagInfo.language == "Common" then
    return "AllLanguage"
  end
  return "Voice:" .. tostring(tagInfo.language)
end

function HotUpdateZipInfo.Build(zipInfoList, paksInfo, skippedNames, persistentDownloadPath, multiLanguage)
  local pakInfoByName = {}
  for _, pakInfo in pairs(paksInfo) do
    pakInfoByName[pakInfo.filename] = pakInfo
  end
  local zipsInfo = {}
  for _, entry in pairs(zipInfoList) do
    local zipName = entry.zip_name
    local downloadPath = StripExtension(zipName) .. "/" .. zipName
    local localPath = Utils.NormalizeLocalPath(persistentDownloadPath .. "/" .. downloadPath)
    local paks = {}
    local hasSkippedMembers = false
    local downloadGroup
    for _, member in pairs(entry.paks) do
      local pakName = GetMemberName(member)
      local pakInfo = pakInfoByName[pakName]
      if nil == pakInfo then
        if not skippedNames[pakName] then
          return nil, string.format("zip %s member %s not in fileinfo", zipName, pakName)
        end
        hasSkippedMembers = true
      elseif "string" ~= type(pakInfo.fullMD5) or pakInfo.fullMD5 == "" then
        return nil, string.format("zip %s member %s full_md5 is empty", zipName, pakName)
      else
        local group = HotUpdateZipInfo.GetDownloadGroup(pakInfo, multiLanguage)
        if nil == downloadGroup then
          downloadGroup = group
        elseif downloadGroup ~= group then
          return nil, string.format("zip %s mixes download groups: %s / %s", zipName, downloadGroup, group)
        end
        pakInfo.zipLocalPath = localPath
        table.insert(paks, pakInfo)
      end
    end
    if hasSkippedMembers and #paks > 0 then
      return nil, "zip mixes skipped and tracked files: " .. zipName
    end
    if 0 == #paks then
      _SP.Logger.Log("HotUpdateZipInfo: skip zip without tracked paks: " .. zipName)
    else
      zipsInfo[localPath] = {
        zipName = zipName,
        version = entry.version,
        remotePath = entry.path,
        downloadPath = downloadPath,
        localPath = localPath,
        fullMD5 = entry.full_md5,
        size = tonumber(entry.size),
        downloadGroup = downloadGroup,
        paks = paks
      }
    end
  end
  local zipByChunk = {}
  for _, pakInfo in pairs(paksInfo) do
    if nil == pakInfo.zipLocalPath then
      return nil, "pak not in any zip: " .. tostring(pakInfo.filename)
    end
    local chunkKey = GetChunkKey(pakInfo)
    local owner = zipByChunk[chunkKey]
    if nil == owner then
      zipByChunk[chunkKey] = pakInfo.zipLocalPath
    elseif owner ~= pakInfo.zipLocalPath then
      return nil, "IoStore files split across zips: " .. chunkKey
    end
  end
  return zipsInfo
end

function HotUpdateZipInfo.NeedsDownload(zipInfo)
  for _, pakInfo in ipairs(zipInfo.paks) do
    if pakInfo.shouldDownload and not pakInfo.isValid then
      return true
    end
  end
  return false
end

function HotUpdateZipInfo.GetPaksSize(zipInfo)
  local size = 0
  for _, pakInfo in ipairs(zipInfo.paks) do
    size = size + (tonumber(pakInfo.size) or 0)
  end
  return size
end

return HotUpdateZipInfo
