local lt_Common_MapUI_TweenAction = {}

function lt_Common_MapUI_TweenAction:OnConstruct(TweenTime, StartValue, EndValue, LuaObject, UpdateCallback, ...)
  self.TweenTime = math.max(TweenTime, 1.0E-6)
  self.AccTime = 0
  self.Alpha = 1
  self.StartValue = StartValue
  self.DeltaValue = EndValue - StartValue
  self.UpdateCallback = {
    LuaObject = LuaObject,
    Callback = UpdateCallback,
    Args = {
      ...
    }
  }
end

function lt_Common_MapUI_TweenAction:TickAction(DeltaSec)
  self.AccTime = self.AccTime + DeltaSec
  if self.AccTime >= self.TweenTime then
    self.Alpha = 1
  else
    self.Alpha = self.AccTime / self.TweenTime
  end
  self:StepAction(self.Alpha)
  return self.Alpha
end

function lt_Common_MapUI_TweenAction:StepAction(Alpha)
  local CurValue = self.StartValue + self.DeltaValue * Alpha
  self.UpdateCallback.Callback(self.UpdateCallback.LuaObject, Alpha, CurValue, table.unpack(self.UpdateCallback.Args))
end

return lt_Common_MapUI_TweenAction
