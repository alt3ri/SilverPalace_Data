local SmallNodeController = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_SmallNode")
local BigNodeController = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_BigNode")
local StartNodeController = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_StartNode")
local cw_WantedPosterTalentUI_InfoNode = {}

function cw_WantedPosterTalentUI_InfoNode:OnConstruct(ParentController, TitleWidget)
  self.ParentController = ParentController
  self.TitleWidget = TitleWidget
  self.WPTalentUISystem = ParentController.WPTalentUISystem
  self.TalentNodeIconType = self.WPTalentUISystem and self.WPTalentUISystem.TalentNodeIconType or {
    Small = 1,
    Big = 2,
    Start = 3
  }
  self.TalentNodeIconWidgetName = self.WPTalentUISystem and self.WPTalentUISystem.TalentNodeIconWidgetName or {
    [1] = "NodeSmall",
    [2] = "NodeMiddle",
    [3] = "NodeStart"
  }
  self.NodeControllerClassMap = {
    [self.TalentNodeIconType.Small] = SmallNodeController,
    [self.TalentNodeIconType.Big] = BigNodeController,
    [self.TalentNodeIconType.Start] = StartNodeController
  }
  self.NodeControllerMap = {}
end

function cw_WantedPosterTalentUI_InfoNode:GetNodeController(IconType)
  local NodeController = self.NodeControllerMap[IconType]
  if not NodeController then
    local ControllerClass = self.NodeControllerClassMap[IconType]
    if not ControllerClass then
      return nil
    end
    NodeController = ControllerClass.New(self.ParentController)
    NodeController.StateAnimEnabled = false
    NodeController.SelectIdleAnimEnabled = false
    self.NodeControllerMap[IconType] = NodeController
  end
  return NodeController
end

function cw_WantedPosterTalentUI_InfoNode:GetMoneyEnough()
  local SelectNodeID = self.WPTalentUISystem:GetSelectNodeID()
  if nil == SelectNodeID then
    return false
  end
  return self.WPTalentUISystem:CheckUnlockNodeNeedPointState(SelectNodeID)
end

function cw_WantedPosterTalentUI_InfoNode:SetNodeDisplay(IconType, NodeState, IconPath)
  self.ParentController.WidgetBinding.SwitcherNodeItem_ActiveWidgetIndex = IconType - 1
  local IconWidgetName = self.TalentNodeIconWidgetName[IconType]
  if not IconWidgetName then
    _SP.Logger.LogWarn(" [WPTalent] cw_WantedPosterTalentUI_InfoNode:SetNodeDisplay() invalid IconType : " .. tostring(IconType))
    return
  end
  local ChangeWidget = self.TitleWidget[IconWidgetName]
  if not ChangeWidget then
    _SP.Logger.LogWarn(" [WPTalent] cw_WantedPosterTalentUI_InfoNode:SetNodeDisplay() widget is nil : " .. IconWidgetName)
    return
  end
  local NodeController = self:GetNodeController(IconType)
  if not NodeController then
    _SP.Logger.LogWarn(" [WPTalent] cw_WantedPosterTalentUI_InfoNode:SetNodeDisplay() controller is nil, IconType : " .. tostring(IconType))
    return
  end
  NodeController:SetNodeWidget(ChangeWidget)
  local UIData = {
    ShowCircle = true,
    NodeState = NodeState,
    TalentNodeIcon = IconPath,
    MoneyEnough = self:GetMoneyEnough()
  }
  NodeController:SetNodeUIData(UIData)
  NodeController:UpdateNodeUIInfo(true)
end

return cw_WantedPosterTalentUI_InfoNode
