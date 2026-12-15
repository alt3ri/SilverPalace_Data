local DynamicScaleSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local json = require("Util/Json/dkjson")

function DynamicScaleSystem:OnInitialize(...)
  _SP.Logger.Log("DynamicScaleSystem OnInitialize")
  self._currentScaleLevel = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest
  self._bDebugging = false
  self._onCurrentScaleLevelChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._DynamicLevelSettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID.SceneDetails
  self._onSettingChangedBindID = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self._onGameSettingChanged, self)
  self:_onCurrentScaleLevelChanged()
end

function DynamicScaleSystem:OnUnInitialize(...)
  _SP.Logger.Log("DynamicScaleSystem OnUnInitialize")
  if self._onSettingChangedBindID then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self._onSettingChangedBindID)
    self._onSettingChangedBindID = nil
  end
  if self._onCurrentScaleLevelChangedDelegate then
    self._onCurrentScaleLevelChangedDelegate:RemoveAll()
    self._onCurrentScaleLevelChangedDelegate = nil
  end
end

function DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(luaobject, callback, ...)
  return self._onCurrentScaleLevelChangedDelegate:Register(luaobject, callback, ...)
end

function DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(BindID)
  if self._onCurrentScaleLevelChangedDelegate then
    self._onCurrentScaleLevelChangedDelegate:UnRegister(BindID)
  end
end

function DynamicScaleSystem:GetCurrentScaleLevel()
  return self._currentScaleLevel
end

function DynamicScaleSystem:DebugPrintCurrentScaleLevel()
  _SP.Logger.LogFormat("DynamicScaleSystem GetCurrentScaleLevel get current level: %d", self._currentScaleLevel)
  return self._currentScaleLevel
end

function DynamicScaleSystem:GetScalePlatform()
  local Platform = _SP.CPPUtil.TargetType()
  if "Win64" == Platform or "Editor" == Platform then
    return _SP.CommonEnumType.EDynamicScalePlatform.PC
  elseif "Android" == Platform or "IOS" == Platform then
    return _SP.CommonEnumType.EDynamicScalePlatform.Mobile
  elseif "PS5" == Platform then
    return _SP.CommonEnumType.EDynamicScalePlatform.Console
  else
    _SP.Logger.LogError("GameSettingSystem:GetCurrentPlatform: Unknown platform: %s", Platform)
    return _SP.CommonEnumType.EDynamicScalePlatform.None
  end
end

function DynamicScaleSystem:SetDebugScaleLevel(ScaleLevel)
  _SP.Logger.LogFormat("DynamicScaleSystem SetDebugScaleLevel: %d", ScaleLevel)
  if ScaleLevel <= 0 then
    _SP.Logger.Log("DynamicScaleSystem SetDebugScaleLevel debug end")
    self._bDebugging = false
    self:_updateCurrentScaleLevel()
    return
  end
  _SP.Logger.Log("DynamicScaleSystem SetDebugScaleLevel debug start")
  if self._currentScaleLevel ~= ScaleLevel then
    _SP.Logger.LogFormat("DynamicScaleSystem SetDebugScaleLevel update debug scale level to: %d", ScaleLevel)
    self._bDebugging = true
    self._currentScaleLevel = ScaleLevel
    if _SP.LuaCoreTicker then
      _SP.LuaCoreTicker:SetCoreTickBudgetInfo_FromScale(self._currentScaleLevel)
    end
    if self._onCurrentScaleLevelChangedDelegate then
      self._onCurrentScaleLevelChangedDelegate:Broadcast(self._currentScaleLevel)
    end
  end
end

function DynamicScaleSystem:_onGameSettingChanged(SettingIDList)
  for SettingID, v in pairs(SettingIDList) do
    if SettingID == self._DynamicLevelSettingID then
      self:_updateCurrentScaleLevel()
    end
  end
end

local GraphicQualityToScaleLevel = {
  [1] = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest,
  [2] = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High,
  [3] = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle,
  [4] = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low,
  [5] = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest
}

function DynamicScaleSystem:_updateCurrentScaleLevel()
  _SP.Logger.Log("DynamicScaleSystem _updateCurrentScaleLevel")
  if self._bDebugging then
    _SP.Logger.Log("DynamicScaleSystem _updateCurrentScaleLevel. Debugging, don't update.")
    return
  end
  local Value = _SP.GameSettingSystem:GetSettingValue(self._DynamicLevelSettingID)
  if Value == _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Custom then
    Value = self:GetCustomGraphicsQuality()
  end
  local ScaleLevel = GraphicQualityToScaleLevel[Value]
  if ScaleLevel and self._currentScaleLevel ~= ScaleLevel then
    _SP.Logger.LogFormat("DynamicScaleSystem _updateCurrentScaleLevel ScaleLevel: %d", ScaleLevel)
    self._currentScaleLevel = ScaleLevel
    self:_onCurrentScaleLevelChanged()
  end
end

function DynamicScaleSystem:_onCurrentScaleLevelChanged()
  if _SP.LuaCoreTicker then
    _SP.LuaCoreTicker:SetCoreTickBudgetInfo_FromScale(self._currentScaleLevel)
  end
  self._onCurrentScaleLevelChangedDelegate:Broadcast(self._currentScaleLevel)
end

function DynamicScaleSystem:UpdateCurrentScaleLevelForPS5(Level)
  if self._bDebugging then
    _SP.Logger.Log("DynamicScaleSystem UpdateCurrentScaleLevelForPS5. Debugging, don't update.")
    return
  end
  local LevelNum = tonumber(Level)
  if nil == LevelNum then
    _SP.Logger.LogError("DynamicScaleSystem UpdateCurrentScaleLevelForPS5 invalid Level: %s", tostring(Level))
    return
  end
  local ScaleLevel = GraphicQualityToScaleLevel[LevelNum]
  if nil == ScaleLevel then
    _SP.Logger.LogError("DynamicScaleSystem UpdateCurrentScaleLevelForPS5 Level out of range: %s", tostring(Level))
    return
  end
  if self._currentScaleLevel == ScaleLevel then
    return
  end
  _SP.Logger.LogFormat("DynamicScaleSystem UpdateCurrentScaleLevelForPS5 Level: %d -> ScaleLevel: %d", LevelNum, ScaleLevel)
  self._currentScaleLevel = ScaleLevel
  self:_onCurrentScaleLevelChanged()
end

function DynamicScaleSystem:GetCustomGraphicsQuality()
  local data = _SP.LoadManager:LoadFileToString("LocalCache/GraphicsQuality.json", "GameSettingSystem", _SP.PathUtil.DirectoryType.Saved)
  if "" == data then
    return nil
  end
  local tem_table = json.decode(data)
  if nil ~= tem_table then
    return tem_table.GraphicsQuality
  end
  return nil
end

function DynamicScaleSystem:GetPresetBeforeCustom()
  local pre = _SP.GraphicsSettingSystem:GetPreGraphicsQuality()
  if nil ~= pre and pre ~= _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Custom then
    return pre
  end
  return _SP.GraphicsSettingSystem:GetPresetBeforeCustom()
end

return DynamicScaleSystem
