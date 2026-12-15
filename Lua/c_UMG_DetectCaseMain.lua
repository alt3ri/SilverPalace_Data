local c_UMG_DetectCaseMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local STATE = {
  VIEW = 1,
  PREPAREPASTE = 2,
  PASTING = 3
}

function c_UMG_DetectCaseMain:OnInitialize()
  self.DetectSystem = self.ParentSubModule.SubSystems.Detect
  self.guideActionId = 0
  local taskSystem = _SP.GetSPGameSystem(UE.USPGameTaskSystem)
  if taskSystem then
    self.bindId_LevelActionStateChange = _SP.DelegateEntry:RegisterMulticastCPPDelegate(taskSystem.SystemOnLevelActionStateChange, self, self.SystemOnLevelActionStateChange)
  end
end

function c_UMG_DetectCaseMain:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId_LevelActionStateChange)
end

function c_UMG_DetectCaseMain:TryGuideButtonClick()
  if 0 ~= self.guideActionId then
    local LuaEventCenter = _SP.GetSPGameSystem(UE.ULuaEventCenter)
    LuaEventCenter:NewGuideButtonClicked(tostring(self.guideActionId))
    local taskSystem = _SP.GetSPGameSystem(UE.USPGameTaskSystem)
    if taskSystem then
      taskSystem:OnLevelActionEnd(self.guideActionId)
    end
    _SP.Logger.Log("OnLevelActionEnd : " .. self.guideActionId)
  end
end

function c_UMG_DetectCaseMain:OnShow()
  self.receiveticBindId = self.ParentSubModule.SubSystems.Detect.OnDetectCoreTick:Register(self, self.OnReceiveTick)
  self.ParentSubModule.SubSystems.Detect.OnKeyCodeMouse0Delegate:Register(self, self.OnKeyCodeMouse0)
  self.State = STATE.VIEW
  self:UpdateLayedClueList()
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)
  local canvas = widgetObj.CanvasPanel_ClueList
  canvas:SetRenderTranslation(UE.FVector2D(0, 300))
  local pastingClue = widgetObj.SizeBox_PastingClue
  pastingClue:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.map_Index_ClueNodeId = {
    [1] = 1,
    [2] = 3,
    [3] = 4,
    [4] = 5
  }
  self.map_TargetNodeId_Index = {
    [2] = 1
  }
  self.map_Index_TargetNodeId = {
    [1] = 2
  }
  self:SetGuide()
end

function c_UMG_DetectCaseMain:SystemOnLevelActionStateChange()
  self:SetGuide()
end

function c_UMG_DetectCaseMain:SetGuide()
  local name, actionId, index = self.ParentSubModule.SubSystems.Detect:GetGuideLevelActionGuideButtonName()
  self.guideActionId = actionId
  if "" ~= name then
    self:OnlyCanClick(name)
    for i = 1, 13 do
      local wgt = self:GetWidgetByName("CanvasPanel_Mask" .. i)
      wgt:SetVisibility(i == index and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  else
    for i = 1, 13 do
      local wgt = self:GetWidgetByName("CanvasPanel_Mask" .. i)
      wgt:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:ResetInteracts()
  end
end

function c_UMG_DetectCaseMain:OnHidden()
  self.ParentSubModule.SubSystems.Detect.OnDetectCoreTick:UnRegister(self.receiveticBindId)
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)
  local anim = widgetObj.ClueListSliderIn
  widgetObj:StopAnimation(anim)
end

function c_UMG_DetectCaseMain:Button_ChangeCase_OnButtonClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:OpenWidget("UMG_DetectCaseListMain")
end

function c_UMG_DetectCaseMain:Button_Target_1_OnButtonClicked()
  if self.State == STATE.VIEW then
    self:PreparePaste()
    for i = 1, 4 do
      if not self.DetectSystem:IsClueCompleted(self:GetClueIdByIndex(i)) then
        local wgt = self:GetWidgetByName("WidgetSwitcher_ClueState" .. i)
        wgt:SetActiveWidgetIndex(1)
      end
    end
  end
end

function c_UMG_DetectCaseMain:Button_ClickedClue1_OnButtonClicked()
  self:PasteTo(1)
end

function c_UMG_DetectCaseMain:Button_ClickedClue2_OnButtonClicked()
  self:PasteTo(2)
end

function c_UMG_DetectCaseMain:Button_ClickedClue3_OnButtonClicked()
  self:PasteTo(3)
end

function c_UMG_DetectCaseMain:Button_ClickedClue4_OnButtonClicked()
  self:PasteTo(4)
end

function c_UMG_DetectCaseMain:Button_GainedClue1_OnButtonClicked()
  self:StateInPaste(1)
end

function c_UMG_DetectCaseMain:Button_GainedClue2_OnButtonClicked()
  self:StateInPaste(2)
end

function c_UMG_DetectCaseMain:Button_GainedClue3_OnButtonClicked()
  self:StateInPaste(3)
end

function c_UMG_DetectCaseMain:Button_GainedClue4_OnButtonClicked()
  self:StateInPaste(4)
end

function c_UMG_DetectCaseMain:Button_Close_OnButtonClicked()
  self.DetectSystem:CloseDetect()
  self:TryGuideButtonClick()
end

function c_UMG_DetectCaseMain:Button_Clues_OnButtonClicked()
  if self.State == STATE.VIEW then
    self:PreparePaste()
  end
end

function c_UMG_DetectCaseMain:Button_BG_OnButtonClicked()
  if self.State == STATE.PREPAREPASTE or self.State == STATE.PASTING then
    local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)
    if self.State == STATE.PREPAREPASTE then
      local anim = widgetObj.ClueListSliderIn
      widgetObj:PlayAnimationReverse(anim)
    end
    local pastingClue = widgetObj.SizeBox_PastingClue
    pastingClue:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:ResetUncompleteNodes()
    self.State = STATE.VIEW
  end
end

function c_UMG_DetectCaseMain:Button_GainedClue1_OnButtonHovered()
  self:HoverMagnify(1)
end

function c_UMG_DetectCaseMain:Button_GainedClue2_OnButtonHovered()
  self:HoverMagnify(2)
end

function c_UMG_DetectCaseMain:Button_GainedClue3_OnButtonHovered()
  self:HoverMagnify(3)
end

function c_UMG_DetectCaseMain:Button_GainedClue4_OnButtonHovered()
  self:HoverMagnify(4)
end

function c_UMG_DetectCaseMain:Button_GainedClue1_OnButtonUnhovered()
  self:HoverReset(1)
end

function c_UMG_DetectCaseMain:Button_GainedClue2_OnButtonUnhovered()
  self:HoverReset(2)
end

function c_UMG_DetectCaseMain:Button_GainedClue3_OnButtonUnhovered()
  self:HoverReset(3)
end

function c_UMG_DetectCaseMain:Button_GainedClue4_OnButtonUnhovered()
  self:HoverReset(4)
end

function c_UMG_DetectCaseMain:Button_ClickedClue1_OnButtonHovered()
  self:ClickedClueHover(1)
end

function c_UMG_DetectCaseMain:Button_ClickedClue2_OnButtonHovered()
  self:ClickedClueHover(2)
end

function c_UMG_DetectCaseMain:Button_ClickedClue3_OnButtonHovered()
  self:ClickedClueHover(3)
end

function c_UMG_DetectCaseMain:Button_ClickedClue4_OnButtonHovered()
  self:ClickedClueHover(4)
end

function c_UMG_DetectCaseMain:Button_ClickedClue1_OnButtonUnhovered()
  self:ClickedClueUnhover(1)
end

function c_UMG_DetectCaseMain:Button_ClickedClue2_OnButtonUnhovered()
  self:ClickedClueUnhover(2)
end

function c_UMG_DetectCaseMain:Button_ClickedClue3_OnButtonUnhovered()
  self:ClickedClueUnhover(3)
end

function c_UMG_DetectCaseMain:Button_ClickedClue4_OnButtonUnhovered()
  self:ClickedClueUnhover(4)
end

function c_UMG_DetectCaseMain:GetWidgetByName(name)
  return self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)[name]
end

function c_UMG_DetectCaseMain:ClickedClueHover(index)
  if self.State == STATE.PASTING then
    local nodeId = self:GetClueNodeIDByIndex(index)
    local clueId = self:GetClueIdByIndex(index)
    if self.DetectSystem:IsClueCompleted(clueId) then
      return
    end
    if not self.DetectSystem:IsPrerequisitesNodeOpen(nodeId) then
      return
    end
    local wgt = self:GetWidgetByName("WidgetSwitcher_ClueState" .. index)
    wgt:SetActiveWidgetIndex(1)
  end
end

function c_UMG_DetectCaseMain:ClickedClueUnhover(index)
  if self.State == STATE.PASTING then
    local clueId = self:GetClueIdByIndex(index)
    if self.DetectSystem:IsClueCompleted(clueId) then
      return
    end
    local wgt = self:GetWidgetByName("WidgetSwitcher_ClueState" .. index)
    wgt:SetActiveWidgetIndex(0)
  end
end

function c_UMG_DetectCaseMain:StateInPaste(index)
  if self.State == STATE.PREPAREPASTE then
    local caseId = self.DetectSystem:GetCurrentCaseId()
    local nodeIdList = self.DetectSystem:GetGainedClueNodeByCaseID(caseId)
    local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)
    local anim = widgetObj.ClueListSliderIn
    widgetObj:PlayAnimationReverse(anim)
    self.State = STATE.PASTING
    local pastingClue = widgetObj.SizeBox_PastingClue
    pastingClue:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    local node = self.DetectSystem:GetDetectNode(nodeIdList[index])
    self.PasteIdx = index
    local clueId = math.ceil(tonumber(node.NodeParam))
    local clue = self.DetectSystem:GetDetectClue(clueId)
    local clueNameWgt = self:GetWidgetByName("TextBlock_ClueName_P")
    clueNameWgt:SetText(clue.TargetTitle)
    imageWgt = self:GetWidgetByName("Image_GainCluePic_P")
    self:ResetUncompleteNodes()
    self:TryGuideButtonClick()
  end
end

function c_UMG_DetectCaseMain:ResetUncompleteNodes()
  for i = 1, 4 do
    local clueId = self:GetClueIdByIndex(i)
    if not self.DetectSystem:IsClueCompleted(clueId) then
      local wgt = self:GetWidgetByName("WidgetSwitcher_ClueState" .. i)
      wgt:SetActiveWidgetIndex(0)
    end
  end
end

function c_UMG_DetectCaseMain:ResetInteracts()
  local list = self:GetWidgetByName("InteractArray")
  for i, v in pairs(list or {}) do
    if v:GetVisibility() ~= UE.ESlateVisibility.Collapsed then
      v:SetVisibility(UE.ESlateVisibility.Visible)
    end
  end
end

function c_UMG_DetectCaseMain:OnlyCanClick(buttonName)
  local list = self:GetWidgetByName("InteractArray")
  for i, v in pairs(list or {}) do
    if v:GetVisibility() ~= UE.ESlateVisibility.Collapsed then
      v:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    end
  end
  local btn = self:GetWidgetByName(buttonName)
  btn:SetVisibility(UE.ESlateVisibility.Visible)
end

function c_UMG_DetectCaseMain:PasteTo(targetClueIdx)
  if self.State == STATE.PASTING then
    local pastClueId = self:GetGainedClueIdByIndex(self.PasteIdx)
    local pasteToNodeId = self:GetClueNodeIDByIndex(targetClueIdx)
    local targetClueId = self:GetClueIdByNodeId(pasteToNodeId)
    if not self.DetectSystem:IsPrerequisitesNodeOpen(pasteToNodeId) then
      if self:GetOtherSubModule("Popup") then
        self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(11019)
      end
      return
    end
    if pastClueId == targetClueId then
      local switcher = self:GetWidgetByName("WidgetSwitcher_ClueState" .. targetClueIdx)
      local pastingClue = self:GetWidgetByName("SizeBox_PastingClue")
      pastingClue:SetVisibility(UE.ESlateVisibility.Collapsed)
      switcher:SetActiveWidgetIndex(2)
      local lineCanvas = self:GetWidgetByName("CanvasPanel_Line" .. targetClueIdx)
      lineCanvas:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
      self.DetectSystem:AddCompleteCase_Test(pasteToNodeId, targetClueIdx)
      local rearTargetNodeList = self.DetectSystem:GetRearTargetNodeList(pasteToNodeId)
      for i, v in pairs(rearTargetNodeList or {}) do
        local id = self.map_TargetNodeId_Index[2]
        local btn = self:GetWidgetByName("Button_Target_" .. id)
        btn:SetVisibility(UE.ESlateVisibility.Visible)
      end
      local bCaseComplete = self.DetectSystem:IsTargetComplete(1)
      local switcher = self:GetWidgetByName("WidgetSwitcher_TargetFinishState_1")
      switcher:SetActiveWidgetIndex(bCaseComplete and 1 or 0)
      local targetBtn = self:GetWidgetByName("Button_Target_1")
      targetBtn:SetVisibility(bCaseComplete and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Visible)
      self.State = STATE.VIEW
      self:TryGuideButtonClick()
    elseif self:GetOtherSubModule("Popup") then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(11020)
    end
  end
end

function c_UMG_DetectCaseMain:HoverMagnify(idx)
  local name = "Button_GainedClue" .. idx
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)[name]
  widgetObj:SetRenderScale(UE.FVector2D(1.1, 1.1))
end

function c_UMG_DetectCaseMain:HoverReset(idx)
  local name = "Button_GainedClue" .. idx
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)[name]
  widgetObj:SetRenderScale(UE.FVector2D(1, 1))
end

function c_UMG_DetectCaseMain:UpdateLayedClueList()
  local caseId = self.DetectSystem:GetCurrentCaseId()
  local clueList = self.DetectSystem:GetDetectClueNodeList(function(v)
    return v.CaseGroup == caseId
  end)
  for i = 1, 4 do
    if clueList[i] then
      local clueId = math.ceil(tonumber(clueList[i].NodeParam))
      local clue = self.DetectSystem:GetDetectClue(clueId)
      local clueNameWgt = self:GetWidgetByName("TextBlock_LayClueName" .. i)
      clueNameWgt:SetText(clue.TargetTitle)
    end
  end
end

function c_UMG_DetectCaseMain:UpdateGainedClueList()
  local caseId = self.DetectSystem:GetCurrentCaseId()
  local nodeIdList = self.DetectSystem:GetGainedClueNodeByCaseID(caseId)
  for i = 1, 4 do
    local root = self:GetWidgetByName("Button_GainedClue" .. i)
    root:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  for i = 1, 4 do
    if nodeIdList[i] then
      local index = nodeIdList[i]
      local root = self:GetWidgetByName("Button_GainedClue" .. i)
      local nodeId = tonumber(nodeIdList[i])
      local node = self.DetectSystem:GetDetectNode(nodeId)
      local clueId = math.ceil(tonumber(node.NodeParam))
      local clue = self.DetectSystem:GetDetectClue(clueId)
      local clueNameWgt = self:GetWidgetByName("TextBlock_GlueName" .. i)
      clueNameWgt:SetText(clue.TargetTitle)
      imageWgt = self:GetWidgetByName("Image_GainCluePic" .. i)
      root:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_DetectCaseMain:UpdateAllTarget()
end

function c_UMG_DetectCaseMain:GetGainedClueIdByIndex(index)
  local caseId = self.DetectSystem:GetCurrentCaseId()
  local nodeIdList = self.DetectSystem:GetGainedClueNodeByCaseID(caseId)
  local nodeId = tonumber(nodeIdList[index])
  local node = self.DetectSystem:GetDetectNode(nodeId)
  return math.ceil(tonumber(node.NodeParam))
end

function c_UMG_DetectCaseMain:GetClueIdByNodeId(nodeId)
  local node = self.DetectSystem:GetDetectNode(nodeId)
  return math.ceil(tonumber(node.NodeParam))
end

function c_UMG_DetectCaseMain:GetClueNodeIDByIndex(index)
  return self.map_Index_ClueNodeId[index]
end

function c_UMG_DetectCaseMain:GetClueIdByIndex(index)
  local nodeId = self:GetClueNodeIDByIndex(index)
  return self:GetClueIdByNodeId(nodeId)
end

function c_UMG_DetectCaseMain:PreparePaste()
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)
  local anim = widgetObj.ClueListSliderIn
  widgetObj:PlayAnimation(anim)
  self.State = STATE.PREPAREPASTE
  self:UpdateGainedClueList()
  self:TryGuideButtonClick()
end

function c_UMG_DetectCaseMain:OnReceiveTick()
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)
  local pastingClue = widgetObj.SizeBox_PastingClue
  local mousePosition = UE.UWidgetLayoutLibrary.GetMousePositionOnViewport(widgetObj)
  pastingClue:SetRenderTranslation(mousePosition)
end

function c_UMG_DetectCaseMain:OnKeyCodeMouse0()
  if 0 ~= self.guideActionId then
    return
  end
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)
  if self.State == STATE.PREPAREPASTE then
    local anim = widgetObj.ClueListSliderIn
    widgetObj:PlayAnimationReverse(anim)
  end
  local pastingClue = widgetObj.SizeBox_PastingClue
  pastingClue:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:ResetUncompleteNodes()
  self.State = STATE.VIEW
end

return c_UMG_DetectCaseMain
