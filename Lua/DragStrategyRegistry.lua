local DragStrategyRegistry = _SP.LuaClass()
DragStrategyRegistry.DragStrategyEnum = {
  E1_DragCamera = 1,
  G_DragCamera = 2,
  C_POV_UIInput_Camera = 3,
  C_DragCamera = 4
}
DragStrategyRegistry.ModNameList = {
  [DragStrategyRegistry.DragStrategyEnum.E1_DragCamera] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategy_E1DragCamera"
  },
  [DragStrategyRegistry.DragStrategyEnum.G_DragCamera] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategy_GDragCamera"
  },
  [DragStrategyRegistry.DragStrategyEnum.C_POV_UIInput_Camera] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategy_CPovCamera"
  },
  [DragStrategyRegistry.DragStrategyEnum.C_DragCamera] = {
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategy_CDragCamera"
  }
}

function DragStrategyRegistry:GetStrategyClass(dragStrategyType)
  return DragStrategyRegistry.ModNameList[dragStrategyType]
end

return DragStrategyRegistry
