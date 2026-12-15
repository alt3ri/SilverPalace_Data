local LuaEventCenter = UnLua.Class()

function LuaEventCenter:OnEnterWorldState_TempFunction(FromWorldState, ToWorldState)
  _SP.WorldStateSystem:OnWorldStateEnter(FromWorldState, ToWorldState)
end

function LuaEventCenter:OnLeaveWorldState_TempFunction(FromWorldState, ToWorldState)
  _SP.WorldStateSystem:OnWorldStateLeave(FromWorldState, ToWorldState)
end

return LuaEventCenter
