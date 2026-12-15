local MainModule_HomeDecoration = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_HomeDecoration.MainModuleConfig = _SP.MakeClass("Module/MainModule_HomeDecoration/MainModuleConfig_HomeDecoration"):New()
MainModule_HomeDecoration.SubModuleListConfig = _SP.MakeClass("Module/MainModule_HomeDecoration/SubModuleList_HomeDecoration"):New()

function MainModule_HomeDecoration:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_HomeDecoration:CheckSubModuleShouldConstructOnLoading(ConfigItem)
  if ConfigItem.SubModuleName == "FakeNetWork" and (not _SP.IsEditor or _SP.NetWork:IsNetMode() or type(_SP.NetWork.RegisterFakeNetHandler) ~= "function") then
    return false
  end
  return MainModule_HomeDecoration.Super.CheckSubModuleShouldConstructOnLoading(self, ConfigItem)
end

function MainModule_HomeDecoration:OnConstruct()
  self._bOnHomeDecoration = false
  self._ConfirmAndPauseModule = nil
  self._PauseHandle = nil
  self._HomeDecorationStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  if _SP.IsEditor and not _SP.NetWork:IsNetMode() then
    local FakeNetWorkManager = require("Module/MainModule_UINavigationTest/GlobalSystem/g_UINavigationFakeNetWorkManager"):New()
    FakeNetWorkManager:OnInitialize(_SP.NetWork)
    _SP.NetWork = FakeNetWorkManager
  end
end

function MainModule_HomeDecoration:_ClearPauseParam()
  if self._ConfirmAndPauseModule and self._PauseHandle then
    self._ConfirmAndPauseModule:ClearPauseParam(self._PauseHandle)
  end
  self._PauseHandle = nil
  self._ConfirmAndPauseModule = nil
end

function MainModule_HomeDecoration:PauseButtonCallBack(PauseButtonType)
  if PauseButtonType == _SP.DataManager.DataEnumTypeConfig.PauseButton.Continue then
    _SP.Logger.Log("MainModule_HomeDecoration:PauseButtonCallBack Continue")
    return
  end
  if PauseButtonType ~= _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    return
  end
  _SP.Logger.Log("MainModule_HomeDecoration:PauseButtonCallBack Quit")
  local HomesteadModule = self:GetSubModule("Homestead")
  if not HomesteadModule then
    _SP.Logger.LogWarn("MainModule_HomeDecoration:PauseButtonCallBack HomesteadModule is nil")
    return
  end
  HomesteadModule:ExitHouseInterior()
end

function MainModule_HomeDecoration:OnInitialize(MainModuleConfig)
  self:_ClearPauseParam()
  self._ConfirmAndPauseModule = self:GetSubModule("ConfirmAndPause")
  if self._ConfirmAndPauseModule then
    local PopupDialogParam = {
      PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.HomeDecoration,
      LuaObject = self,
      PauseButtonCallback = self.PauseButtonCallBack
    }
    self._PauseHandle = self._ConfirmAndPauseModule:SetPauseParam(PopupDialogParam)
    if not self._PauseHandle then
      _SP.Logger.LogWarn("MainModule_HomeDecoration:OnInitialize SetPauseParam failed")
    end
  else
    _SP.Logger.LogWarn("MainModule_HomeDecoration:OnInitialize ConfirmAndPauseModule is nil")
  end
  self._bOnHomeDecoration = true
  self._HomeDecorationStateChangedDelegate:Broadcast(true)
end

function MainModule_HomeDecoration:OnUnInitialize()
  self._bOnHomeDecoration = false
  self._HomeDecorationStateChangedDelegate:Broadcast(false)
  self._HomeDecorationStateChangedDelegate:RemoveAll()
  self:_ClearPauseParam()
end

function MainModule_HomeDecoration:IsOnHomeDecoration()
  return self._bOnHomeDecoration == true
end

function MainModule_HomeDecoration:RegisterHomeDecorationStateChanged(LuaObject, Callback)
  return self._HomeDecorationStateChangedDelegate:Register(LuaObject, Callback)
end

function MainModule_HomeDecoration:UnRegisterHomeDecorationStateChanged(BindID)
  self._HomeDecorationStateChangedDelegate:UnRegister(BindID)
end

return MainModule_HomeDecoration
