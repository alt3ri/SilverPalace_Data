local RichTextReParser = {}
local RichTextUtilConfig = require("Util/RichTextUtil/RichTextUtilConfig")

local function InitNestedTable(tbl, keys)
  local current = tbl
  for _, key in ipairs(keys) do
    current[key] = current[key] or {}
    current = current[key]
  end
  return current
end

function RichTextReParser:OnConstruct()
  self.reParserNameList = RichTextUtilConfig.ReParserNameList
  self.cachedText = {}
  self.requireReparseText = {}
  self.bIsChanged = false
  self._parserCache = {}
  self.cachedTextWithWidgetLuaBinding = {}
  self.requireReparseTextWithLuaBinding = {}
  self._parserCacheWithLuaBinding = {}
end

function RichTextReParser:OnInitialize()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.OnGameSettingChangedHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnGameSettingChanged)
end

function RichTextReParser:OnUnInitialize()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  if self.OnGameSettingChangedHandle then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.OnGameSettingChangedHandle)
    self.OnGameSettingChangedHandle = nil
  end
end

function RichTextReParser:CleanCachedText(ViewModelName, ControllerID, FieldName)
  if not self.cachedTextWithWidgetLuaBinding[ViewModelName] then
    return
  end
  if not self.cachedTextWithWidgetLuaBinding[ViewModelName][ControllerID] then
    return
  end
  if not self.cachedTextWithWidgetLuaBinding[ViewModelName][ControllerID][FieldName] then
    return
  end
  self.cachedTextWithWidgetLuaBinding[ViewModelName][ControllerID][FieldName][RichTextUtilConfig.ParserType.InputTypeOnly] = nil
  self.cachedTextWithWidgetLuaBinding[ViewModelName][ControllerID][FieldName][RichTextUtilConfig.ParserType.InputActionImage] = nil
end

function RichTextReParser:TryRememberRichTextStringInVMLuaBinding(ViewModelName, ParserNameList, ControllerID, FieldName, Line)
  InitNestedTable(self.cachedTextWithWidgetLuaBinding, {
    ViewModelName,
    ControllerID,
    FieldName
  })
  self.cachedTextWithWidgetLuaBinding[ViewModelName][ControllerID][FieldName] = {}
  local parserSet = {}
  for k, _ in pairs(ParserNameList) do
    parserSet[k] = true
  end
  local UniqueFieldName = ControllerID .. FieldName
  for _, ReParserName in ipairs(self.reParserNameList) do
    if parserSet[ReParserName] then
      self.cachedTextWithWidgetLuaBinding[ViewModelName][ControllerID][FieldName][ReParserName] = Line
      self._parserCacheWithLuaBinding[ReParserName] = self._parserCacheWithLuaBinding[ReParserName] or {}
      self._parserCacheWithLuaBinding[ReParserName][ViewModelName] = self._parserCacheWithLuaBinding[ReParserName][ViewModelName] or {}
      self._parserCacheWithLuaBinding[ReParserName][ViewModelName][UniqueFieldName] = {ControllerID = ControllerID, FieldName = FieldName}
    end
  end
end

function RichTextReParser:ForgetBindingText(ViewModelName, ControllerID, FieldName)
  if nil == ControllerID or nil == FieldName then
    return
  end
  local Key = ControllerID .. FieldName
  local Controllers = self.cachedTextWithWidgetLuaBinding[ViewModelName]
  if Controllers and Controllers[ControllerID] then
    Controllers[ControllerID][FieldName] = nil
  end
  local Pending = self.requireReparseTextWithLuaBinding[ViewModelName]
  if Pending then
    Pending[Key] = nil
  end
  for _, Views in pairs(self._parserCacheWithLuaBinding) do
    if Views[ViewModelName] then
      Views[ViewModelName][Key] = nil
    end
  end
end

function RichTextReParser:EnqueueLuaBindingReparseForParsers(ChangedParserNames)
  local UnionFieldKeyMap = {}
  for _, ChangedParserName in ipairs(ChangedParserNames) do
    local ParserTargets = self._parserCacheWithLuaBinding[ChangedParserName] or {}
    for ViewModelName, FieldMap in pairs(ParserTargets) do
      for UniqueFieldName, CachedInfo in pairs(FieldMap) do
        local UniqueFieldKey = ViewModelName .. "\000" .. UniqueFieldName
        if nil == UnionFieldKeyMap[UniqueFieldKey] then
          UnionFieldKeyMap[UniqueFieldKey] = {
            ViewModelName = ViewModelName,
            UniqueFieldName = UniqueFieldName,
            CachedInfo = CachedInfo
          }
        end
      end
    end
  end
  for _, UnionFieldRecord in pairs(UnionFieldKeyMap) do
    local ViewModelName = UnionFieldRecord.ViewModelName
    local UniqueFieldName = UnionFieldRecord.UniqueFieldName
    local CachedInfo = UnionFieldRecord.CachedInfo
    local ControllerID = CachedInfo.ControllerID
    local FieldName = CachedInfo.FieldName
    local CachedTextRowByParser = self.cachedTextWithWidgetLuaBinding[ViewModelName][ControllerID][FieldName]
    if CachedTextRowByParser then
      local TargetText
      for _, ChangedParserType in ipairs(ChangedParserNames) do
        TargetText = CachedTextRowByParser[ChangedParserType]
        if TargetText then
          break
        end
      end
      if TargetText then
        self.requireReparseTextWithLuaBinding[ViewModelName] = self.requireReparseTextWithLuaBinding[ViewModelName] or {}
        self.requireReparseTextWithLuaBinding[ViewModelName][UniqueFieldName] = {
          Line = TargetText,
          ControllerID = ControllerID,
          FieldName = FieldName
        }
        self.bIsChanged = true
      end
    end
  end
end

function RichTextReParser:OnInputDeviceChanged()
  self:EnqueueLuaBindingReparseForParsers({
    RichTextUtilConfig.ParserType.InputActionImage,
    RichTextUtilConfig.ParserType.InputTypeOnly
  })
end

function RichTextReParser:OnGameSettingChanged(changed_setting_id)
  for _, v in pairs(changed_setting_id) do
    if true == v then
      self:OnParserChange(RichTextUtilConfig.ParserType.InputActionImage)
      break
    end
  end
end

function RichTextReParser:OnParserChange(ChangedParserName)
  local NonBindingParserTargets = self._parserCache[ChangedParserName] or {}
  for ViewModelID, FieldMap in pairs(NonBindingParserTargets) do
    local ViewModelCachedTextByField = self.cachedText[ViewModelID]
    if ViewModelCachedTextByField then
      self.requireReparseText[ViewModelID] = self.requireReparseText[ViewModelID] or {}
      for FieldName, _ in pairs(FieldMap) do
        local FieldNameToParserTextMap = ViewModelCachedTextByField[FieldName]
        if FieldNameToParserTextMap then
          local TargetText = FieldNameToParserTextMap[ChangedParserName]
          if TargetText then
            self.requireReparseText[ViewModelID][FieldName] = TargetText
            self.bIsChanged = true
          end
        end
      end
    end
  end
  local LuaBindingParserTargets = self._parserCacheWithLuaBinding[ChangedParserName] or {}
  for ViewModelName, FieldMap in pairs(LuaBindingParserTargets) do
    self.requireReparseTextWithLuaBinding[ViewModelName] = self.requireReparseTextWithLuaBinding[ViewModelName] or {}
    for UniqueFieldName, CachedInfo in pairs(FieldMap) do
      local ControllerID = CachedInfo.ControllerID
      local FieldName = CachedInfo.FieldName
      local TargetText = self.cachedTextWithWidgetLuaBinding[ViewModelName][ControllerID][FieldName][ChangedParserName]
      if TargetText then
        self.requireReparseTextWithLuaBinding[ViewModelName][UniqueFieldName] = {
          Line = TargetText,
          ControllerID = ControllerID,
          FieldName = FieldName
        }
        self.bIsChanged = true
      end
    end
  end
end

function RichTextReParser:RegistViewmodel(ViewModelID)
  self.cachedText[ViewModelID] = self.cachedText[ViewModelID] or {}
  self.cachedTextWithWidgetLuaBinding[ViewModelID] = self.cachedTextWithWidgetLuaBinding[ViewModelID] or {}
end

function RichTextReParser:UnRegistViewmodel(ViewModelID)
  self.cachedText[ViewModelID] = nil
  for _, cache in pairs(self._parserCache) do
    cache[ViewModelID] = nil
  end
  self.requireReparseText[ViewModelID] = nil
  self.cachedTextWithWidgetLuaBinding[ViewModelID] = nil
  for _, cache in pairs(self._parserCacheWithLuaBinding) do
    cache[ViewModelID] = nil
  end
  self.requireReparseTextWithLuaBinding[ViewModelID] = nil
end

function RichTextReParser:RequestReParse()
  _SP.Logger.Log("RichTextReParser: RequestReparse text")
  for ViewModelName, fields in pairs(self.requireReparseTextWithLuaBinding) do
    local vm = _SP.UIManager:GetViewModel(ViewModelName)
    if vm then
      for UniqueFieldName, TextInfo in pairs(fields) do
        local Text = TextInfo.Line
        local ControllerID = TextInfo.ControllerID
        local FieldName = TextInfo.FieldName
        vm:SetWidgetLuaBindingRichTextValue(ControllerID, FieldName, Text)
      end
    else
      _SP.Logger.LogWarn("ViewModel not found: " .. tostring(ViewModelName))
    end
  end
  self.bIsChanged = false
  self.requireReparseTextWithLuaBinding = {}
end

function RichTextReParser:OnCoreTick(DeltaTime)
  if self.bIsChanged == true then
    self:RequestReParse()
  end
end

return RichTextReParser
