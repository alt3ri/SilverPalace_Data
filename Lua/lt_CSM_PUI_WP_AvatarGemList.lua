local lt_CSM_PUI_WP_AvatarGemList = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function lt_CSM_PUI_WP_AvatarGemList:OnConstruct_Extend(bIsMainCharacter)
  self.bIsMainCharacter = bIsMainCharacter or false
  self.GemSlotControllerList = {}
  _SP.Logger.LogFormat("lt_CSM_PUI_WP_AvatarGemList:OnConstruct_Extend ParentSystem=%s WidgetBP=%s", tostring(self.ParentSystem), tostring(self.WidgetBP))
  for GemIndex = 1, 3 do
    local GemWidget = self.WidgetBP and self.WidgetBP["ActivatorItem_V2_" .. GemIndex]
    if GemWidget then
      local GemSlotController = self.ParentSystem:GetWidgetController("UMG_WP_HilbertActivatorItem", GemWidget)
      if GemSlotController then
        GemSlotController:SetIsMainCharacter(self.bIsMainCharacter)
        GemSlotController:BindClickedEvent(self, self.OnGemSlotClicked)
        self.GemSlotControllerList[GemIndex] = GemSlotController
      end
    end
  end
end

function lt_CSM_PUI_WP_AvatarGemList:OnDestruct_Extend()
  if self.GemSlotControllerList then
    for _, GemSlotController in pairs(self.GemSlotControllerList) do
      if GemSlotController then
        GemSlotController:Release()
      end
    end
    self.GemSlotControllerList = nil
  end
end

function lt_CSM_PUI_WP_AvatarGemList:SetIsMainCharacter(bIsMainCharacter)
  self.bIsMainCharacter = bIsMainCharacter
  if self.GemSlotControllerList then
    for _, GemSlotController in pairs(self.GemSlotControllerList) do
      if GemSlotController then
        GemSlotController:SetIsMainCharacter(bIsMainCharacter)
      end
    end
  end
end

function lt_CSM_PUI_WP_AvatarGemList:RefreshGemData(bShowGem, MaxGemNum, GemData)
  if self.WidgetBP then
    self.WidgetBP:SetVisibility(bShowGem and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if not self.GemSlotControllerList then
    return
  end
  _SP.Logger.LogFormat("lt_CSM_PUI_WP_AvatarGemList:RefreshGemData bShowGem=%s MaxGemNum=%s SlotCount=%s", tostring(bShowGem), tostring(MaxGemNum), tostring(self.GemSlotControllerList and _SP.CountOfTableValue(self.GemSlotControllerList) or 0))
  for GemIndex = 1, 3 do
    local GemSlotController = self.GemSlotControllerList[GemIndex]
    if GemSlotController then
      local GemWidget = self.WidgetBP and self.WidgetBP["ActivatorItem_V2_" .. GemIndex]
      if MaxGemNum >= GemIndex then
        if GemWidget then
          GemWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        end
        local GemID
        if GemData and GemData[GemIndex] and GemData[GemIndex].GemID and GemData[GemIndex].GemID > 0 then
          GemID = GemData[GemIndex].GemID
        end
        GemSlotController:SetGemID(GemID)
      else
        if GemWidget then
          GemWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        GemSlotController:SetGemID(nil)
      end
    end
  end
end

function lt_CSM_PUI_WP_AvatarGemList:OnGemSlotClicked()
  _SP.SystemFunctionController:SwitchMutexGroup("HilbertActivatorBagUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {BagType = 1}, false)
end

return lt_CSM_PUI_WP_AvatarGemList
