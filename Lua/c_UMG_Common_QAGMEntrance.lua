local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local c_UMG_Common_QAGMEntrance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function NormalizeEntryButton(self)
  local button = self.WidgetBP and self.WidgetBP.Button_OpenQAGM
  local slot = button and button.Slot
  if nil == slot or nil == UE or type(UE.FVector2D) ~= "function" then
    return
  end
  pcall(function()
    if type(slot.SetAnchors) == "function" then
      local anchors = slot:GetAnchors()
      anchors.Minimum, anchors.Maximum = UE.FVector2D(0, 1), UE.FVector2D(0, 1)
      slot:SetAnchors(anchors)
    end
    if "function" == type(slot.SetAlignment) then
      slot:SetAlignment(UE.FVector2D(0, 1))
    end
    if "function" == type(slot.SetPosition) then
      slot:SetPosition(UE.FVector2D(-14, -714))
    end
  end)
end

function c_UMG_Common_QAGMEntrance:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_OpenQAGM_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_OpenQAGM_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_OpenQAGM_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_OpenQAGM_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_OpenQAGM_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  Visuals.ApplyFonts(self.WidgetBP)
  NormalizeEntryButton(self)
  if self.ParentSubModule and type(self.ParentSubModule.SyncEntranceButtonVisible) == "function" then
    self.ParentSubModule:SyncEntranceButtonVisible()
  end
end

function c_UMG_Common_QAGMEntrance:OnUnInitialize()
end

function c_UMG_Common_QAGMEntrance:OnShow()
  NormalizeEntryButton(self)
  if self.ParentSubModule and type(self.ParentSubModule.SyncEntranceButtonVisible) == "function" then
    self.ParentSubModule:SyncEntranceButtonVisible()
    if "function" == type(self.ParentSubModule.IsConflictingGMPanelOpen) and self.ParentSubModule:IsConflictingGMPanelOpen() then
      self.ParentSubModule:HideQAGMButton()
    end
  end
end

function c_UMG_Common_QAGMEntrance:OnHidden()
end

function c_UMG_Common_QAGMEntrance:BindEvent_Button_OpenQAGM_OnClicked()
  if self.bIsShow == false or self.IsTearingDown == true or self.ParentSubModule == nil or true == self.ParentSubModule.IsTearingDown then
    return false
  end
  local result = self.ParentSubModule:OpenPanel()
  return false ~= result
end

return c_UMG_Common_QAGMEntrance
