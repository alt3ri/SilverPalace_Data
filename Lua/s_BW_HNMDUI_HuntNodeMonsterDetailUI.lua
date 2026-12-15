local s_BW_HNMDUI_HuntNodeMonsterDetailUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:OnConstruct(waitingList)
end

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HuntNodeMonsterDetailUI,
    AudioID = 0,
    WidgetName = "UMG_HuntDetailsUI_MonsterDetails_Popup"
  })
end

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:OnSystemFunctionActive(Params)
  local Params = Params.ActiveParams.HuntNodeMonsterDetailUI
  if not Params then
    _SP.Logger.LogError("s_BW_HNMDUI_HuntNodeMonsterDetailUI:OnSystemFunctionActive: Params is nil")
    return
  end
  if not Params.SelectIndexN or not Params.BossList then
    return
  end
  self.SelectIndexN = Params.SelectIndexN
  self.MonsterList = Params.BossList
  _SP.Logger.Log("[s_BW_HNMDUI_HuntNodeMonsterDetailUI] OnSystemFunctionActive")
  self.ViewModel:OpenWidget("UMG_HuntDetailsUI_MonsterDetails_Popup")
end

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:GetMonsterList()
  return self.MonsterList
end

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:GetSelectIndex()
  return self.SelectIndexN
end

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:OnSystemFunctionDeActive(Params)
  _SP.Logger.Log("[s_BW_HNMDUI_HuntNodeMonsterDetailUI] OnSystemFunctionDeActive")
  self.ViewModel:CloseWidget("UMG_HuntDetailsUI_MonsterDetails_Popup")
end

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  end
end

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:OnInitializeNetworkData(waitingList)
end

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:OnActive()
end

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:OnClear(waitingList)
end

function s_BW_HNMDUI_HuntNodeMonsterDetailUI:OnUnInitialize()
end

return s_BW_HNMDUI_HuntNodeMonsterDetailUI
