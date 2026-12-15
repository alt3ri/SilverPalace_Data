local c_UMG_HitState = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HitState:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HitType = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HitVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BurningVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ParentSubModule.SubSystems.HitState.OnBeAboutToDieBegin:Bind(self, self.OnBeAboutToDieBegin)
  self.ParentSubModule.SubSystems.HitState.OnBeAboutToDieEnd:Bind(self, self.OnBeAboutToDieEnd)
  self.ParentSubModule.SubSystems.HitState.OnMinorInjury:Bind(self, self.OnMinorInjury)
  self.ParentSubModule.SubSystems.HitState.OnModerateInjury:Bind(self, self.OnModerateInjury)
  self.ParentSubModule.SubSystems.HitState.OnFewRecover:Bind(self, self.OnFewRecover)
  self.ParentSubModule.SubSystems.HitState.OnManyRecover:Bind(self, self.OnManyRecover)
  self.ParentSubModule.SubSystems.HitState.OnBurningBegin:Bind(self, self.OnBurningBegin)
  self.ParentSubModule.SubSystems.HitState.OnBurningBreak:Bind(self, self.OnBurningBreak)
  self.ParentSubModule.SubSystems.HitState.OnBurningEnd:Bind(self, self.OnBurningEnd)
  self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
end

function c_UMG_HitState:OnBeAboutToDieBegin(...)
  self.WidgetBP:PlayAnimation(self.WidgetBP.BeAboutToDie_Anim_Begin)
end

function c_UMG_HitState:OnBeAboutToDieEnd(...)
  self.WidgetBP:PlayAnimation(self.WidgetBP.BeAboutToDie_Anim_End)
end

function c_UMG_HitState:OnMinorInjury(...)
  self:SetWidgetLuaBindingValue("HitType", 0)
  self.WidgetBP:PlayAnimation(self.WidgetBP.MinorInjury_Anim)
  if self.CommonUISubModule then
    self.CommonUISubModule:PlayMainUIControllerAnim("HUD_Shake")
  end
end

function c_UMG_HitState:OnModerateInjury(...)
  self:SetWidgetLuaBindingValue("HitType", 1)
  self.WidgetBP:PlayAnimation(self.WidgetBP.ModerateInjury_Anim)
  if self.CommonUISubModule then
    self.CommonUISubModule:PlayMainUIControllerAnim("HUD_Shake")
  end
end

function c_UMG_HitState:OnFewRecover(...)
  self:SetWidgetLuaBindingValue("HitType", 2)
  self:PlayAnimation("FewRecover_Anim")
end

function c_UMG_HitState:OnManyRecover(...)
  self:SetWidgetLuaBindingValue("HitType", 3)
  self:PlayAnimation("ManyRecover_Anim")
end

function c_UMG_HitState:ManyRecover_Anim_OnAnimationEnd()
end

function c_UMG_HitState:FewRecover_Anim_OnAnimationEnd()
end

function c_UMG_HitState:OnBurningBegin(...)
  self:SetWidgetLuaBindingValue("BurningVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayAnimation("BurningState_Anim_Switch")
end

function c_UMG_HitState:OnBurningBreak(...)
  self:SetWidgetLuaBindingValue("BurningVisibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_HitState:OnBurningEnd(...)
  self:PlayAnimation("BurningState_Anim_Switch", 0, 1, 1)
end

function c_UMG_HitState:OnUnInitialize()
  self.ParentSubModule.SubSystems.HitState.OnBeAboutToDieBegin:UnBind()
  self.ParentSubModule.SubSystems.HitState.OnBeAboutToDieEnd:UnBind()
  self.ParentSubModule.SubSystems.HitState.OnMinorInjury:UnBind()
  self.ParentSubModule.SubSystems.HitState.OnModerateInjury:UnBind()
  self.ParentSubModule.SubSystems.HitState.OnFewRecover:UnBind()
  self.ParentSubModule.SubSystems.HitState.OnManyRecover:UnBind()
  self.ParentSubModule.SubSystems.HitState.OnBurningBegin:UnBind()
  self.ParentSubModule.SubSystems.HitState.OnBurningBreak:UnBind()
  self.ParentSubModule.SubSystems.HitState.OnBurningEnd:UnBind()
end

function c_UMG_HitState:OnShow()
end

function c_UMG_HitState:OnHidden()
end

return c_UMG_HitState
