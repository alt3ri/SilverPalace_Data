local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")
local lt_CSM_CBN_CaseWidgetStyleApply = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetStyleApply")
local lt_CSM_CBN_CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
local BoardUMGTypeEnum = _SP.DataManager.DataEnumTypeConfig.BoardUMGType
local lc_NodeState_Clue = _SP.MakeClass("/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")

function lc_NodeState_Clue:MarkBoardFillingPresented(ClueID)
  self._BoardFillingLastClueID = ClueID
end

function lc_NodeState_Clue:OnCluePresentationFromLayout(WidgetBP, board, ClueID, bOnBoard, logicalNodeId)
  self:ApplyClueBoardPresentation(board, ClueID, bOnBoard, logicalNodeId)
end

function lc_NodeState_Clue:ApplyClueBoardPresentation(board, ClueID, bOnBoard, logicalNodeId)
  self._BoardForBoardInteraction = board
  local WidgetBP = self.WidgetBP
  if not WidgetBP then
    return
  end
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UnbindBoardGamepadBindsIfAny()
  if bOnBoard then
    WidgetBP.Switch_State:SetActiveWidgetIndex(0)
    local dragSys = board and board._GetDragSys and board:_GetDragSys() or nil
    local undoVis = dragSys and dragSys.IsClueRecallable and dragSys:IsClueRecallable(ClueID) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    if WidgetBP.Img_UndoIcon and WidgetBP.Img_UndoIcon.SetVisibility then
      WidgetBP.Img_UndoIcon:SetVisibility(undoVis)
      _SP.Logger.LogFormat("[CBN_ClueUndo] ClueNode \232\167\146\230\160\135(\229\143\175\230\146\164\228\184\139) ClueID=%d \229\143\175\232\167\129\230\128\167=%s", ClueID, tostring(undoVis))
    end
    if board and board:GetEnableDebug() then
      _SP.Logger.LogFormat("[CBN_ANIM] ClueCommonIn ClueID=%d NodeID=%s bInUIAnim=%s", ClueID, tostring(logicalNodeId), tostring(board.bInUIAnimState))
    end
    local bWasCollapsed = WidgetBP:GetVisibility() == UE.ESlateVisibility.Collapsed
    WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local bPlayedPresentation = false
    if WidgetBP.Common_In then
      local bCommonInReplay = self._BoardPresentationLastClueID == ClueID and not bWasCollapsed
      if not bCommonInReplay then
        bPlayedPresentation = true
        _SP.Logger.LogFormat("[CBN_COMMONIN] ApplyClueBoardPresentation ClueID=%s play Common_In", tostring(ClueID))
        WidgetBP:PlayAnimation(WidgetBP.Common_In)
      else
        _SP.Logger.LogFormat("[CBN_COMMONIN] ApplyClueBoardPresentation ClueID=%s \229\183\178\229\177\149\231\164\186\232\183\179\232\191\135\233\135\141\230\146\173", tostring(ClueID))
      end
    end
    if WidgetBP.Item_Filling then
      local bFillingReplay = self._BoardFillingLastClueID == ClueID and not bWasCollapsed
      if not bFillingReplay then
        bPlayedPresentation = true
        WidgetBP:PlayAnimation(WidgetBP.Item_Filling)
      end
    end
    if bPlayedPresentation then
      self._BoardPresentationLastClueID = ClueID
      self._BoardFillingLastClueID = ClueID
    end
    local BoardImagePath = board:_GetClueBoardImagePath(ClueID)
    if BoardImagePath then
      board.IconLoader:LoadIcon(BoardImagePath, board, board.OnLoadBoardImage, WidgetBP, "Img_ClueIcon", "ClueBoard")
    end
    local styleRow = board:GetCaseWidgetStyleRow()
    if styleRow then
      lt_CSM_CBN_CaseWidgetStyleApply.ApplyForBoardUmgType({
        styleRow = styleRow,
        boardUmgType = BoardUMGTypeEnum.Clue,
        widgetBP = WidgetBP,
        iconLoader = board.IconLoader,
        owner = board
      })
    end
    self:UnbindBoardCppClickIfAny()
    self._BoardCppClickBindId = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnClicked, self, self.OnBoardClueClicked, ClueID)
    self:UnbindBoardGamepadBindsIfAny()
    if WidgetBP.Btn_ClickArea_Gamepad and WidgetBP.Btn_ClickArea_Gamepad.OnClicked then
      self._BoardGamepadClickedBindId = _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea_Gamepad.OnClicked, self, self.OnBoardClueClicked, ClueID)
      _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] ClueNode \230\179\168\229\134\140\230\137\139\230\159\132A\233\148\174\231\130\185\229\135\187(Btn_ClickArea_Gamepad) ClueID=%d", ClueID)
    end
  else
    WidgetBP.Switch_State:SetActiveWidgetIndex(2)
    WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if WidgetBP.Img_UndoIcon and WidgetBP.Img_UndoIcon.SetVisibility then
      WidgetBP.Img_UndoIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
      _SP.Logger.LogFormat("[CBN_ClueUndo] ClueNode \231\169\186\230\167\189\233\154\144\232\151\143\232\167\146\230\160\135 ClueID=%d", ClueID)
    end
  end
end

function lc_NodeState_Clue:OnBoardClueClicked(DelegateID, ClueID)
  local board = self._BoardForBoardInteraction
  if not board then
    return
  end
  if board.bInUIAnimState then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] ClueOnClick - ClueID: %d", ClueID)
  board.ParentSubModule.Delegate_OpenBoardSidebar:Broadcast(ClueID, board.ParentSubModule.SubModuleConfig.DetailsType.Clue)
end

function lc_NodeState_Clue:UnbindBoardNodePresentationBinds()
  Base.UnbindBoardNodePresentationBinds(self)
  self._BoardForBoardInteraction = nil
end

function lc_NodeState_Clue:OnHidden(WidgetIndex)
  local bp = self.WidgetBP
  if bp and WidgetIndex == self.WidgetIndex then
    local mapRows = lt_CSM_CBN_CaseWidgetTable.GetMappingRowsForBoardUmgType(BoardUMGTypeEnum.Clue)
    for _, mrow in ipairs(mapRows) do
      if mrow.CaseWidgetTableName == "ClueSelectionImagePath" then
        local comp = mrow.CaseWidgetUMGComponentName
        if comp then
          local img = bp[comp]
          if img and img.SetOpacity then
            img:SetOpacity(0)
          end
        end
        break
      end
    end
  end
  Base.OnHidden(self, WidgetIndex)
end

return lc_NodeState_Clue
