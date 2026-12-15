local c_UMG_MapBoundary_Tips = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MapBoundary_Tips:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if self.BottomPopupModule then
    self.BottomPopupSystem = self.BottomPopupModule:GetSubModuleSystem("BottomPopup")
  end
  self.Info = {}
end

function c_UMG_MapBoundary_Tips:OnUnInitialize()
  self.Info = {}
end

function c_UMG_MapBoundary_Tips:OnShow()
  self:PlayAnimation("Prompt_Loop", 0, 0)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Tips_Text", self.Info.Data.TipTextID)
end

function c_UMG_MapBoundary_Tips:OnHidden()
  self:StopAnimation("Prompt_Loop")
  if self.CloseHandle then
    local AiwWallModule = self:GetOtherSubModule("AirWall")
    if AiwWallModule then
      AiwWallModule:UnRegisterOnAirWallExitInnerBorder(self.CloseHandle)
    end
  end
  self.CloseHandle = nil
end

function c_UMG_MapBoundary_Tips:OnLoadData(TipInfo)
  self.Info = TipInfo
  local AiwWallModule = self:GetOtherSubModule("AirWall")
  if AiwWallModule then
    if not AiwWallModule:GetIsInAirWallArea() then
      _SP.Logger.Log("s_CSM_BP_BottomPopup:\229\189\147\229\137\141\228\184\141\229\164\132\228\186\142\230\146\173\230\148\190\231\138\182\230\128\129\239\188\140\231\155\180\230\142\165\228\184\141\230\146\173\230\148\190")
      self.BottomPopupSystem:OnShowTipEnd()
      return
    end
    self.CloseHandle = AiwWallModule:RegisterOnAirWallExitInnerBorder(self, self.TryCloseWidget)
  end
  self.BottomPopupSystem:OnLoadDataFinished()
end

function c_UMG_MapBoundary_Tips:TryCloseWidget()
  if self.BottomPopupSystem then
    self.BottomPopupSystem:TryCloseWidget(self.ControllerID)
  end
end

return c_UMG_MapBoundary_Tips
