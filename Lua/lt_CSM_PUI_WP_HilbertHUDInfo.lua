local lt_CSM_PUI_WP_HilbertHUDInfo = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function lt_CSM_PUI_WP_HilbertHUDInfo:OnConstruct_Extend()
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.WantedPosterGameplayModule then
    _SP.Logger.LogWarn("lt_CSM_PUI_WP_HilbertHUDInfo:OnConstruct_Extend => WantedPosterGameplayModule \228\184\186\231\169\186")
    return
  end
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("lt_CSM_PUI_WP_HilbertHUDInfo:OnConstruct_Extend => PlayerDetailDataModule \228\184\186\231\169\186")
    return
  end
  self.ItemID = self.WantedPosterGameplayModule:GetWPCurrencyID()
  self.OnItemDataChangedHandle = self.PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.OnItemDataChanged)
  self.WidgetBP.Text_Tilte:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000023))
  self:RefreshProgress()
  self:RefreshItemCount()
  self:RefreshIcon()
  self.bIsShow = false
  self.bItemDataChanged = false
end

function lt_CSM_PUI_WP_HilbertHUDInfo:OnDestruct_Extend()
  if self.OnItemDataChangedHandle then
    self.PlayerDetailDataModule:UnRegisterOnBagItemChanged(self.OnItemDataChangedHandle)
    self.OnItemDataChangedHandle = nil
  end
end

function lt_CSM_PUI_WP_HilbertHUDInfo:SetIsShow(bIsShow)
  if bIsShow and self.bItemDataChanged and self.WidgetBP.Digital_switch then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Digital_switch)
  end
  self.bItemDataChanged = false
  self.bIsShow = bIsShow
end

function lt_CSM_PUI_WP_HilbertHUDInfo:OnItemDataChanged(ItemDataList)
  if not self.ItemID then
    return
  end
  for _, ItemData in pairs(ItemDataList) do
    if ItemData.ItemID == self.ItemID then
      self:RefreshItemCount(true)
      break
    end
  end
  if self.WidgetBP.Digital_switch then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Digital_switch)
  end
  self.bItemDataChanged = true
end

function lt_CSM_PUI_WP_HilbertHUDInfo:RefreshProgress()
  local CurProgress = 0
  local MaxProgress = 0
  local WantedStepInfo = self.WantedPosterGameplayModule:GetWantedStepInfo()
  if not WantedStepInfo then
    return
  end
  local P_WantedPosterProcessTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterProcessTable)
  if not P_WantedPosterProcessTable then
    return
  end
  local RouteID = WantedStepInfo.RouterID
  local CurMaxStepInfo = {StepCount = -1, StepType = 1}
  for _, Config in pairs(P_WantedPosterProcessTable) do
    if Config.RouteID == RouteID and Config.StepCount and Config.StepCount > CurMaxStepInfo.StepCount then
      CurMaxStepInfo.StepCount = Config.StepCount
      CurMaxStepInfo.StepType = Config.StepType
    end
  end
  MaxProgress = 2 == CurMaxStepInfo.StepType and CurMaxStepInfo.StepCount - 1 or CurMaxStepInfo.StepCount
  CurProgress = WantedStepInfo.CurrentStepInfo and WantedStepInfo.CurrentStepInfo.Step or 0
  if CurProgress == CurMaxStepInfo.StepCount and 2 == CurMaxStepInfo.StepType then
    local formatStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000204)
    local showText = _SP.LocalizeUtil.FormatText(formatStr, tostring(CurProgress) .. "/")
    self.WidgetBP.Text_Progress:SetText(showText)
    self.WidgetBP.Text_Progress_1:SetText("")
  else
    self.WidgetBP.Text_Progress:SetText(tostring(CurProgress))
    self.WidgetBP.Text_Progress_1:SetText("/" .. tostring(MaxProgress))
  end
  if self.WidgetBP.Digital_Beats then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Digital_Beats)
  end
end

function lt_CSM_PUI_WP_HilbertHUDInfo:RefreshItemCount(bPlayAnimation)
  if not self.PlayerDetailDataModule or not self.ItemID then
    return
  end
  local Count = self.PlayerDetailDataModule:GetItemCount(self.ItemID)
  self.WidgetBP.Text_Num:SetText(Count)
  if bPlayAnimation then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Digital_switch)
  end
end

function lt_CSM_PUI_WP_HilbertHUDInfo:RefreshIcon()
  if not self.ItemID or not self.PlayerDetailDataModule then
    return
  end
  local ItemInfo = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(self.ItemID)
  if ItemInfo then
    self:LoadIcon(ItemInfo.Icon, self, self.OnLoadedIcon, self.WidgetBP.Img_Icon)
  end
end

function lt_CSM_PUI_WP_HilbertHUDInfo:OnLoadedIcon(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

return lt_CSM_PUI_WP_HilbertHUDInfo
