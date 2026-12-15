local c_UMG_CreateRole_SelectGender = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CreateRole_SelectGender:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CreateRoleModule = self:GetOtherSubModule("CreateRole")
  if self.CreateRoleModule == nil then
    _SP.Logger.LogError("c_UMG_CreateRole_SelectGender:OnInitialize self.CreateRoleModule == nil")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_Tips_Text", 1011200014)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
  self.FemaleXPrecent = self:GetInitXPrecent(false)
  self.MaleXPrecent = self:GetInitXPrecent(true)
end

function c_UMG_CreateRole_SelectGender:OnCoreTick(DeltaTime)
  if not self.IsStartTick then
    return
  end
  if not self.PlayerController then
    self.PlayerController = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
  end
  self:UpdateFocusAndButton(self.WidgetBP.Vector_3D_WoMan, false)
  self:UpdateFocusAndButton(self.WidgetBP.Vector_3D_Man, true)
end

function c_UMG_CreateRole_SelectGender:UpdateFocusAndButton(WorldVector, IsMale)
  local worldPos = UE.FVector(WorldVector[1], WorldVector[2], WorldVector[3])
  local ButtonWidget = IsMale and self.WidgetBP.Button_Male or self.WidgetBP.Button_Female
  local TipsWidget = IsMale and self.WidgetBP.Tips_Right or self.WidgetBP.Tips_Left
  local bOnScreen, WidgetPos = UE.UWidgetLayoutLibrary.ProjectWorldLocationToWidgetPosition(self.PlayerController, worldPos, nil, false)
  if not bOnScreen then
    return
  end
  local tipsSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(TipsWidget)
  tipsSlot:SetPosition(WidgetPos)
  local Precent = IsMale and self.MaleXPrecent or self.FemaleXPrecent
  local ButtonSlot = ButtonWidget.Slot
  local ButtonWidth = ButtonSlot:GetSize().X
  local buttonX = WidgetPos.X - ButtonWidth * (Precent - ButtonSlot:GetAlignment().X)
  ButtonSlot:SetPosition(UE.FVector2D(buttonX, ButtonSlot:GetPosition().Y))
end

function c_UMG_CreateRole_SelectGender:GetInitXPrecent(IsMale)
  local ButtonWidget = IsMale and self.WidgetBP.Button_Male or self.WidgetBP.Button_Female
  local TipsWidget = IsMale and self.WidgetBP.Tips_Right or self.WidgetBP.Tips_Left
  local BtnSlot = ButtonWidget.Slot
  local WidgetPos = TipsWidget.Slot:GetPosition()
  return (WidgetPos.X - BtnSlot:GetPosition().X) / BtnSlot:GetSize().X + BtnSlot:GetAlignment().X
end

function c_UMG_CreateRole_SelectGender:OnUnInitialize()
  self.CreateRoleModule = nil
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self.FemaleXPrecent = nil
  self.MaleXPrecent = nil
  self.IsStartTick = nil
  self.PlayerController = nil
end

function c_UMG_CreateRole_SelectGender:OnShow()
  self.IsStartTick = true
end

function c_UMG_CreateRole_SelectGender:OnHidden()
  self.IsStartTick = false
end

function c_UMG_CreateRole_SelectGender:BindEvent_Button_Female_OnClicked()
  self.WidgetBP.Tips_Left:PlayAnimation(self.WidgetBP.Tips_Left.Click)
  if self.CreateRoleModule then
    self.CreateRoleModule:ChooseSister()
  end
end

function c_UMG_CreateRole_SelectGender:BindEvent_Button_Female_OnHovered()
  self.WidgetBP.Tips_Left:StopAnimation(self.WidgetBP.Tips_Left.OnUnhovered)
  self.WidgetBP.Tips_Left:PlayAnimation(self.WidgetBP.Tips_Left.OnHovered)
end

function c_UMG_CreateRole_SelectGender:BindEvent_Button_Female_OnUnhovered()
  self.WidgetBP.Tips_Left:PlayAnimation(self.WidgetBP.Tips_Left.OnUnhovered)
  self.WidgetBP.Tips_Left:StopAnimation(self.WidgetBP.Tips_Left.OnHovered)
end

function c_UMG_CreateRole_SelectGender:BindEvent_Button_Female_OnPressed()
  self.WidgetBP.Tips_Left:PlayAnimation(self.WidgetBP.Tips_Left.Click)
end

function c_UMG_CreateRole_SelectGender:BindEvent_Button_Female_OnReleased()
  self.WidgetBP.Tips_Left:PlayAnimationReverse(self.WidgetBP.Tips_Left.Click)
end

function c_UMG_CreateRole_SelectGender:BindEvent_Button_Male_OnClicked()
  if self.CreateRoleModule then
    self.CreateRoleModule:ChooseBrother()
  end
end

function c_UMG_CreateRole_SelectGender:BindEvent_Button_Male_OnHovered()
  self.WidgetBP.Tips_Right:StopAnimation(self.WidgetBP.Tips_Right.OnUnhovered)
  self.WidgetBP.Tips_Right:PlayAnimation(self.WidgetBP.Tips_Right.OnHovered)
end

function c_UMG_CreateRole_SelectGender:BindEvent_Button_Male_OnUnhovered()
  self.WidgetBP.Tips_Right:StopAnimation(self.WidgetBP.Tips_Right.OnHovered)
  self.WidgetBP.Tips_Right:PlayAnimation(self.WidgetBP.Tips_Right.OnUnhovered)
end

function c_UMG_CreateRole_SelectGender:BindEvent_Button_Male_OnPressed()
  self.WidgetBP.Tips_Right:PlayAnimation(self.WidgetBP.Tips_Right.Click)
end

function c_UMG_CreateRole_SelectGender:BindEvent_Button_Male_OnReleased()
  self.WidgetBP.Tips_Right:PlayAnimationReverse(self.WidgetBP.Tips_Right.Click)
end

return c_UMG_CreateRole_SelectGender
