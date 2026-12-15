local SM_Common_Friend = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_Friend.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Friend/SMC_Common_Friend"):New()
SM_Common_Friend.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Friend/SL_Common_Friend"):New()

function SM_Common_Friend:OnInitialize(MainModuleConfig)
  self:SetTabWidgetName("UMG_Friend_Management")
end

function SM_Common_Friend:OnUnInitialize()
end

function SM_Common_Friend:OnTabInitialize(tab_current, tab_before, waiting_list)
  local FriendListUI = self.SubSystems.FriendListUI
  if FriendListUI and FriendListUI.OnTabInitialize then
    FriendListUI:OnTabInitialize(tab_current, tab_before, waiting_list)
  end
  local FriendRecommendedUI = self.SubSystems.FriendRecommendedUI
  if FriendRecommendedUI and FriendRecommendedUI.OnTabInitialize then
    FriendRecommendedUI:OnTabInitialize(tab_current, tab_before, waiting_list)
  end
  local FriendPSListUI = self.SubSystems.FriendPSListUI
  if FriendPSListUI and FriendPSListUI.OnTabInitialize then
    FriendPSListUI:OnTabInitialize(tab_current, tab_before, waiting_list)
  end
end

function SM_Common_Friend:OnTabUnInitialize(tab_current, tab_next)
  local FriendListUI = self.SubSystems.FriendListUI
  if FriendListUI and FriendListUI.OnTabUnInitialize then
    FriendListUI:OnTabUnInitialize(tab_current, tab_next)
  end
  local FriendRecommendedUI = self.SubSystems.FriendRecommendedUI
  if FriendRecommendedUI and FriendRecommendedUI.OnTabUnInitialize then
    FriendRecommendedUI:OnTabUnInitialize(tab_current, tab_next)
  end
  local FriendPSListUI = self.SubSystems.FriendPSListUI
  if FriendPSListUI and FriendPSListUI.OnTabUnInitialize then
    FriendPSListUI:OnTabUnInitialize(tab_current, tab_next)
  end
end

function SM_Common_Friend:OnTabActive(tab_current, tab_before)
  _SP.Logger.Log(string.format("[SM_Common_Friend:OnTabActive] tab_current=%s, tab_before=%s", tostring(tab_current), tostring(tab_before)))
  local FriendUI = self.SubSystems.FriendUI
  if FriendUI then
    FriendUI:SetCurrentTabIDFromTabContent(tab_current)
  end
  self.Super.Super.OnTabActive(self, tab_current, tab_before)
end

function SM_Common_Friend:OnTabActiveFinish()
  _SP.Logger.Log(string.format("[SM_Common_Friend:OnTabActiveFinish]"))
  self.Super.Super.OnTabActiveFinish(self)
end

function SM_Common_Friend:OnTabDeActive(tab_current, tab_next)
  _SP.Logger.Log(string.format("[SM_Common_Friend:OnTabDeActive] tab_current=%s, tab_next=%s", tostring(tab_current), tostring(tab_next)))
  local FriendUI = self.SubSystems.FriendUI
  if FriendUI then
    FriendUI:ClearCurrentTabID()
  end
  local WidgetName = self:GetTabWidgetName()
  local ViewModel = self:GetViewModel()
  local Child = WidgetName and ViewModel and ViewModel:GetWidgetLuaObject(WidgetName)
  if Child and Child.bIsShow and nil ~= tab_next then
    Child.bNeedPlayCommonOutAnimation = false
    self.Super.Super.OnTabDeActive(self, tab_current, tab_next)
    Child.bNeedPlayCommonOutAnimation = true
    return
  end
  self.Super.Super.OnTabDeActive(self, tab_current, tab_next)
end

function SM_Common_Friend:GetTabSwitchParams(tab_data)
  local MainFrameModule = self:GetMainFrameModule()
  local CfgTabID = MainFrameModule and MainFrameModule.SubModuleConfig and MainFrameModule.SubModuleConfig.TabID or {}
  local CustomData = tab_data and tab_data.CustomData
  local TabID = type(CustomData) == "table" and CustomData.ID or CfgTabID.FriendList
  if TabID == CfgTabID.FriendList then
    local FriendListUI = self.SubSystems.FriendListUI
    if FriendListUI and FriendListUI.GetTabSwitchParams then
      return FriendListUI:GetTabSwitchParams(tab_data)
    end
  end
  return nil
end

function SM_Common_Friend:GetMainFrameModule()
  return self:GetTabContainer()
end

return SM_Common_Friend
