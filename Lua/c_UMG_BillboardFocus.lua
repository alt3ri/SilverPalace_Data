local c_UMG_BillboardFocus = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_BillboardFocus:OnInitialize()
  self.Timer_AnimInEnd = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_AnimInEnd:Bind(self, self.Dot_In_OnAnimationEnd)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  if self.WidgetBP and self.WidgetBP.Dot_In then
    self.WidgetBP:StopAllAnimations()
    self.WidgetBP:PlayAnimation(self.WidgetBP.Dot_In)
    self.Timer_AnimInEnd:Start(false, math.min(self.WidgetBP.Dot_In:GetEndTime(), 1))
  end
end

function c_UMG_BillboardFocus:OnUnInitialize()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self.Timer_AnimInEnd = nil
end

function c_UMG_BillboardFocus:OnCoreTick(DeltaTime)
  self.Timer_AnimInEnd:TickEvent(DeltaTime)
end

function c_UMG_BillboardFocus:Dot_In_OnAnimationEnd()
  if self.WidgetBP and self.WidgetBP.Dot_Loop then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Dot_Loop, 0, 0)
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self.Timer_AnimInEnd = nil
end

return c_UMG_BillboardFocus
