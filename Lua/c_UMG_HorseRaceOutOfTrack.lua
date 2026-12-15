local c_UMG_HorseRaceOutOfTrack = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRaceOutOfTrack:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if self.BottomPopupModule then
    self.BottomPopupSystem = self.BottomPopupModule:GetSubModuleSystem("BottomPopup")
  end
  self.Info = {}
end

function c_UMG_HorseRaceOutOfTrack:OnUnInitialize()
  self.Info = {}
end

function c_UMG_HorseRaceOutOfTrack:OnShow()
  self:PlayAnimation("Prompt_Loop", 0, 0)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Tips_Text", self.Info.Data.TextID)
end

function c_UMG_HorseRaceOutOfTrack:OnHidden()
  self:StopAnimation("Prompt_Loop")
  local HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
  if HorseRaceHudSystemModule then
    local HorseRaceHudSystem = HorseRaceHudSystemModule:GetSubModuleSystem("HorseRaceHudSystem")
    if self.CloseHandle then
      HorseRaceHudSystem.Delegate_CloseResetTip:UnRegister(self.CloseHandle)
      self.CloseHandle = nil
    end
  end
end

function c_UMG_HorseRaceOutOfTrack:OnLoadData(TipInfo)
  self.Info = TipInfo
  local HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
  if HorseRaceHudSystemModule then
    local HorseRaceHudSystem = HorseRaceHudSystemModule:GetSubModuleSystem("HorseRaceHudSystem")
    if HorseRaceHudSystem and not HorseRaceHudSystem.bShowOutOfTrackTip then
      self.BottomPopupSystem:OnShowTipEnd()
      return
    end
    if HorseRaceHudSystem then
      self.CloseHandle = HorseRaceHudSystem.Delegate_CloseResetTip:Register(self, self.TryCloseWidget)
    end
  end
  self.BottomPopupSystem:OnLoadDataFinished()
end

function c_UMG_HorseRaceOutOfTrack:TryCloseWidget()
  if self.BottomPopupSystem then
    self.BottomPopupSystem:TryCloseWidget(self.ControllerID)
  end
end

return c_UMG_HorseRaceOutOfTrack
