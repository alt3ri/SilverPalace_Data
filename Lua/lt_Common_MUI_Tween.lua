local lt_Common_MUI_Tween = {}

function lt_Common_MUI_Tween:OnConstruct()
  self.TweenActionMap = {}
  self.UpdateCallback = nil
  self.Alpha = 0
  self.AccTime = 0
  self.TweenTime = 0
  self.bStarted = false
  self.ParamPool = _SP.BaseType.SimpleObjectPool:new({})
  self.ParamPool:Prepare(5)
end

function lt_Common_MUI_Tween:IsInTween()
  return self.bStarted
end

function lt_Common_MUI_Tween:StartTween(TweenTime)
  if self.bStarted then
    return
  end
  self.bStarted = true
  self.TweenTime = TweenTime
  self.AccTime = 0
  self.Alpha = 0
end

function lt_Common_MUI_Tween:StopAndResetTween()
  self.bStarted = false
  self.AccTime = 0
  self.Alpha = 0
  for Key, _ in pairs(self.TweenActionMap) do
    self:RemoveAction(Key)
  end
end

function lt_Common_MUI_Tween:RemoveAction(Key)
  local TweenAction = self.TweenActionMap[Key]
  if TweenAction then
    self.ParamPool:PushObject(TweenAction)
    self.TweenActionMap[Key] = nil
  end
end

function lt_Common_MUI_Tween:TickTween(DeltaTime)
  if self.Alpha >= 1 then
    self:StopAndResetTween()
    return
  end
  if not self.bStarted then
    return
  end
  self.AccTime = self.AccTime + DeltaTime
  if self.AccTime >= self.TweenTime then
    self.Alpha = 1
  else
    self.Alpha = self.AccTime / self.TweenTime
  end
  for Key, TweenAction in pairs(self.TweenActionMap) do
    if self.Alpha >= 1 then
      TweenAction.CurValue = TweenAction.EndValue
    else
      TweenAction.CurValue = TweenAction.StartValue + TweenAction.DeltaValue * self.Alpha
    end
  end
  self:HandleCallback()
end

function lt_Common_MUI_Tween:GetActionCurValue(Key)
  local TweenAction = self.TweenActionMap[Key]
  if TweenAction then
    return TweenAction.CurValue
  end
  return nil
end

function lt_Common_MUI_Tween:AddAction(Key, StartValue, EndValue)
  local Param = self.ParamPool:PopObject()
  Param.StartValue = StartValue
  Param.EndValue = EndValue
  Param.DeltaValue = EndValue - StartValue
  Param.CurValue = StartValue
  self.TweenActionMap[Key] = Param
end

function lt_Common_MUI_Tween:BindUpdateCallback(LuaObject, UpdateCallback, ...)
  if self.UpdateCallback then
    self.ParamPool:PushObject(self.UpdateCallback.Args)
    self.ParamPool:PushObject(self.UpdateCallback)
  end
  local Param = self.ParamPool:PopObject()
  Param.LuaObject = LuaObject
  Param.Callback = UpdateCallback
  Param.Args = self.ParamPool:PopObject()
  for i = 1, select("#", ...) do
    Param.Args[i] = select(i, ...)
  end
  self.UpdateCallback = Param
end

function lt_Common_MUI_Tween:HandleCallback()
  if self.UpdateCallback and self.UpdateCallback.Callback then
    self.UpdateCallback.Callback(self.UpdateCallback.LuaObject, self.Alpha, table.unpack(self.UpdateCallback.Args))
  end
end

return lt_Common_MUI_Tween
