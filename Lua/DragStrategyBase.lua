local DragStrategyBase = _SP.LuaClass()
DragStrategyBase.EDragReason = {
  LeftMouse = 0,
  RightMouse = 1,
  Touch = 2,
  Key = 3,
  HoverMouse = 4
}

function DragStrategyBase:Init(dialogue, context)
  self._dialogue = dialogue
  self._context = context
  self.bDragRequiresPressedMouse = true
  self.bEnableMouseRight = false
  self.bUsePointerDragEvents = false
  self:OnInit()
end

function DragStrategyBase:UpdateContext(context)
  self._context = context
end

function DragStrategyBase:OnInit()
end

function DragStrategyBase:OnInputDeviceChanged(InputDeviceType)
end

function DragStrategyBase:OnDragStart(DelegateID, X, Y, Type)
end

function DragStrategyBase:OnDrag(DelegateID, X, Y, Type)
end

function DragStrategyBase:OnDragEnd(DelegateID, X, Y, Type)
end

function DragStrategyBase:OnCoreTick(DeltaTime)
end

function DragStrategyBase:OnRightMouseStart(DelegateID, X, Y, Type)
end

function DragStrategyBase:OnRightMouseEnd(DelegateID, X, Y, Type)
end

function DragStrategyBase:OnShowOptions()
end

function DragStrategyBase:OnHideOptions()
end

function DragStrategyBase:OnReset()
end

return DragStrategyBase
