local c_UMG_Capture_PickUp_Aim = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Capture_PickUp_Aim:OnInitialize()
end

function c_UMG_Capture_PickUp_Aim:OnUnInitialize()
end

function c_UMG_Capture_PickUp_Aim:OnShow()
end

function c_UMG_Capture_PickUp_Aim:OnHidden()
end

function c_UMG_Capture_PickUp_Aim:OnOpen()
  self:StopAnimation("Fade_Out")
  self.ViewModel:OpenWidget(self.WidgetName)
  self:PlayAnimation("Admission_In")
end

function c_UMG_Capture_PickUp_Aim:OnClose()
  self:StopAnimation("Ongoing_Loop")
  self:PlayAnimation("Fade_Out")
end

function c_UMG_Capture_PickUp_Aim:Admission_In_OnAnimationEnd()
  self:PlayAnimation("Ongoing_Loop", 0, 0, 0, 1, true)
end

function c_UMG_Capture_PickUp_Aim:Fade_Out_OnAnimationEnd()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_Capture_PickUp_Aim
