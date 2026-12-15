local SM_WP_WantedPosterBackground = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContainerUI)
SM_WP_WantedPosterBackground.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterBackground/SMC_WP_WantedPosterBackground"):New()
SM_WP_WantedPosterBackground.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterBackground/SL_WP_WantedPosterBackground"):New()

function SM_WP_WantedPosterBackground:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterBackground:OnUnInitialize()
end

function SM_WP_WantedPosterBackground:OnTabPreActive(tab_current, tab_before)
  local WantedPosterBackgroundSystem = self:GetSubModuleSystem("WantedPosterBackground")
  if WantedPosterBackgroundSystem and tab_current and tab_current.Name then
    WantedPosterBackgroundSystem:AttachWidgetToBackground(tonumber(tab_current.Name))
  end
end

function SM_WP_WantedPosterBackground:TryExitSystem()
  local WantedPosterBackgroundSystem = self:GetSubModuleSystem("WantedPosterBackground")
  if WantedPosterBackgroundSystem then
    WantedPosterBackgroundSystem:TryExitSystem()
  end
end

function SM_WP_WantedPosterBackground:SetBackgroundWidgetBindingValue(WidgetBindingName, Value)
  local Bg_Lua = self.ViewModel:GetWidgetLuaObject("Bg_Lua")
  if Bg_Lua then
    Bg_Lua:SetWidgetLuaBindingValue(WidgetBindingName, Value)
  end
end

function SM_WP_WantedPosterBackground:CheckIsRefreshReward(...)
  local WantedPosterBackgroundSystem = self:GetSubModuleSystem("WantedPosterBackground")
  if WantedPosterBackgroundSystem then
    return WantedPosterBackgroundSystem:CheckIsRefreshReward(...)
  end
end

function SM_WP_WantedPosterBackground:SetConfirmButtonDisable(bDisable)
  local ViewModel = self:GetViewModel()
  if ViewModel then
    local Background_Lua = ViewModel:GetWidgetLuaObject("UMG_WantedPoster_Background")
    if Background_Lua then
      Background_Lua:SetConfirmButtonDisable(bDisable)
    end
  end
end

function SM_WP_WantedPosterBackground:HideButton()
  local ViewModel = self:GetViewModel()
  if ViewModel then
    local Background_Lua = ViewModel:GetWidgetLuaObject("UMG_WantedPoster_Background")
    if Background_Lua then
      Background_Lua:HideButton()
    end
  end
end

function SM_WP_WantedPosterBackground:TryCloseAllTips()
  local tipsModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  if nil ~= tipsModule then
    tipsModule:CloseFloatingWindow()
  end
end

return SM_WP_WantedPosterBackground
