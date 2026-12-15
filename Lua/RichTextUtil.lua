local RichTextUtil = {}
local RichTextUtilConfig = _SP.MakeClass("Util/RichTextUtil/RichTextUtilConfig").New()
RichTextUtil.RichTextParserList = _SP.DeclarationUtil.LuaArray()
local MaxRoundTime = 4
local replaceInfoPool = {}
local tempStringTable = {}
local Json = require("Util/Json/dkjson")

local function IsStartIndexOccupied(OccupiedIntervalList, StartIndex)
  local LeftIndex, RightIndex = 1, #OccupiedIntervalList
  while LeftIndex <= RightIndex do
    local MidIndex = math.floor((LeftIndex + RightIndex) / 2)
    local Interval = OccupiedIntervalList[MidIndex]
    if StartIndex < Interval.StartIndex then
      RightIndex = MidIndex - 1
    elseif StartIndex > Interval.EndIndex then
      LeftIndex = MidIndex + 1
    else
      return true
    end
  end
  return false
end

local function MergeOccupiedInterval(OccupiedIntervalList, StartIndex, EndIndex)
  local InsertIndex = 1
  while InsertIndex <= #OccupiedIntervalList and StartIndex > OccupiedIntervalList[InsertIndex].EndIndex do
    InsertIndex = InsertIndex + 1
  end
  local MergeStartIndex, MergeEndIndex = StartIndex, EndIndex
  local ScanIndex = InsertIndex
  while ScanIndex <= #OccupiedIntervalList and MergeEndIndex >= OccupiedIntervalList[ScanIndex].StartIndex do
    if MergeStartIndex > OccupiedIntervalList[ScanIndex].StartIndex then
      MergeStartIndex = OccupiedIntervalList[ScanIndex].StartIndex
    end
    if MergeEndIndex < OccupiedIntervalList[ScanIndex].EndIndex then
      MergeEndIndex = OccupiedIntervalList[ScanIndex].EndIndex
    end
    ScanIndex = ScanIndex + 1
  end
  local RemoveCount = ScanIndex - InsertIndex
  if RemoveCount > 0 then
    for ShiftIndex = InsertIndex, #OccupiedIntervalList - RemoveCount do
      OccupiedIntervalList[ShiftIndex] = OccupiedIntervalList[ShiftIndex + RemoveCount]
    end
    for ClearIndex = #OccupiedIntervalList - RemoveCount + 1, #OccupiedIntervalList do
      OccupiedIntervalList[ClearIndex] = nil
    end
  end
  table.insert(OccupiedIntervalList, InsertIndex, {StartIndex = MergeStartIndex, EndIndex = MergeEndIndex})
end

local function GetReplaceInfo()
  return table.remove(replaceInfoPool) or {}
end

local function ReleaseReplaceInfo(ReplaceInfo)
  ReplaceInfo.startIndex = nil
  ReplaceInfo.endIndex = nil
  ReplaceInfo.Tex = nil
  ReplaceInfo.RichTextParserType = nil
  ReplaceInfo.MatchedRegEx = nil
  replaceInfoPool[#replaceInfoPool + 1] = ReplaceInfo
end

local function DoMatchString(SourceString, InActiveParserTypes, bIgnoreReParserType)
  local ReplaceList = {}
  local OccupiedIntervalList = {}
  local ParserList = _SP.RichTextUtil.RichTextParserList
  local IgnoreReParserType = {}
  if bIgnoreReParserType then
    for _, ReParserType in pairs(RichTextUtilConfig.ReParserNameList) do
      IgnoreReParserType[ReParserType] = true
    end
  end
  for i = 1, #ParserList do
    local Parser = ParserList:Get(i)
    local ParserType = Parser:GetParserType()
    if not bIgnoreReParserType or not IgnoreReParserType[ParserType] then
      local RegEx = Parser.CachedRegEx
      if nil == RegEx then
        RegEx = Parser:GetRegEx()
      end
      local startIndex, endIndex = string.find(SourceString, RegEx, 1)
      while startIndex do
        if not IsStartIndexOccupied(OccupiedIntervalList, startIndex) then
          InActiveParserTypes[ParserType] = true
          local ReplaceInfo = GetReplaceInfo()
          ReplaceInfo.startIndex = startIndex
          ReplaceInfo.endIndex = endIndex
          ReplaceInfo.Tex = Parser:ParseMatchedLine(string.sub(SourceString, startIndex, endIndex))
          ReplaceInfo.RichTextParserType = ParserType
          ReplaceInfo.MatchedRegEx = RegEx
          ReplaceList[#ReplaceList + 1] = ReplaceInfo
          MergeOccupiedInterval(OccupiedIntervalList, startIndex, endIndex)
        end
        startIndex, endIndex = string.find(SourceString, RegEx, endIndex + 1)
      end
    end
  end
  return ReplaceList
end

function RichTextUtil.TryRichTextConversation(Line, bIgnoreReParserType)
  if not Line or "" == Line then
    return Line, {}
  end
  if not string.find(Line, "<", 1, true) then
    return Line, {}
  end
  local TempLine = Line
  local ActiveParserTypes = {}
  local RoundNum = 0
  local ReplaceList = DoMatchString(TempLine, ActiveParserTypes, bIgnoreReParserType)
  while #ReplaceList > 0 and RoundNum < MaxRoundTime do
    if #ReplaceList > 1 then
      table.sort(ReplaceList, function(a, b)
        return a.startIndex < b.startIndex
      end)
    end
    local lastEndIndex = 0
    local tableIdx = 1
    for i = 1, #ReplaceList do
      local ReplaceInfo = ReplaceList[i]
      if ReplaceInfo.startIndex > lastEndIndex + 1 then
        tempStringTable[tableIdx] = string.sub(TempLine, lastEndIndex + 1, ReplaceInfo.startIndex - 1)
        tableIdx = tableIdx + 1
      end
      tempStringTable[tableIdx] = ReplaceInfo.Tex
      tableIdx = tableIdx + 1
      lastEndIndex = ReplaceInfo.endIndex
    end
    if lastEndIndex < #TempLine then
      tempStringTable[tableIdx] = string.sub(TempLine, lastEndIndex + 1)
      tableIdx = tableIdx + 1
    end
    TempLine = table.concat(tempStringTable)
    for k = 1, tableIdx do
      tempStringTable[k] = nil
    end
    for i = 1, #ReplaceList do
      ReleaseReplaceInfo(ReplaceList[i])
    end
    RoundNum = RoundNum + 1
    ReplaceList = DoMatchString(TempLine, ActiveParserTypes, bIgnoreReParserType)
  end
  return TempLine, ActiveParserTypes
end

function RichTextUtil.RegisterRichTextParser(RichTextParser)
  if nil == RichTextParser or nil == RichTextParser.GetRegEx then
    _SP.Logger.LogError("RichTextParser is nil or GetRegEx is nil, cannot register parser")
    return
  end
  if nil == RichTextParser:GetRegEx() then
    _SP.Logger.LogWarn("RichTextParser %s RegEx is nil", RichTextParser:GetParserType())
    return
  end
  RichTextParser.CachedRegEx = RichTextParser:GetRegEx()
  local ParserType = RichTextParser:GetParserType()
  local RichTextParserPriority = RichTextUtilConfig.RichTextParserPriority[ParserType]
  RichTextParser.RichTextParserPriority = RichTextParserPriority
  _SP.RichTextUtil.RichTextParserList:Add(RichTextParser)
  _SP.RichTextUtil.RichTextParserList.Sort(_SP.RichTextUtil.RichTextParserList, function(a, b)
    return a.RichTextParserPriority < b.RichTextParserPriority
  end)
  RichTextParser:OnRegisterParser()
end

function RichTextUtil.UnRegisterRichTextParser(RichTextParser)
  _SP.RichTextUtil.RichTextParserList:Remove(RichTextParser)
  _SP.RichTextUtil.RichTextParserList.Sort(_SP.RichTextUtil.RichTextParserList, function(a, b)
    return a.RichTextParserPriority < b.RichTextParserPriority
  end)
  RichTextParser.CachedRegEx = nil
  RichTextParser:OnUnRegisterParser()
end

function RichTextUtil:MakePopupLinkContent(textContent, infoList)
  local pattern = "<popuplink>(.-)</>"
  local tagTemplate = "<popuplink content=\"%s\">%s</>"
  if not textContent or "" == textContent or type(infoList) ~= "table" then
    return ""
  end
  local buffer = {}
  local info = {}
  local tempStringTable = {}
  local lastPos = 1
  local infoIndex = 1
  local startPos = 1
  local endPos = 1
  local keyWord = ""
  local contentStr = ""
  while true do
    startPos, endPos, keyWord = string.find(textContent, pattern, lastPos)
    if not startPos or not endPos then
      buffer[#buffer + 1] = string.sub(textContent, lastPos)
      break
    end
    if lastPos < startPos then
      buffer[#buffer + 1] = string.sub(textContent, lastPos, startPos - 1)
    end
    info = infoList[infoIndex]
    infoIndex = infoIndex + 1
    if info then
      local jsonStr = Json.encode(info)
      if jsonStr then
        buffer[#buffer + 1] = string.format(tagTemplate, jsonStr, keyWord)
      else
        _SP.Logger.LogError("MakePopupLinkContent json encode failed")
        buffer[#buffer + 1] = string.sub(textContent, startPos, endPos)
      end
    else
      buffer[#buffer + 1] = string.sub(textContent, startPos, endPos)
    end
    lastPos = endPos + 1
  end
  return table.concat(buffer)
end

return RichTextUtil
