local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")
local lt_CSM_CBN_CaseWidgetTable = require("Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/lt_CSM_CBN_CaseWidgetTable")
local BoardUMGTypeEnum = _SP.DataManager.DataEnumTypeConfig.BoardUMGType
local lc_NodeState_Board = _SP.MakeClass("/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")

function lc_NodeState_Board:_GetPlayTagImageMouseDownDelegate(mainStageShellBp)
  if not mainStageShellBp then
    return nil, nil
  end
  local cb = mainStageShellBp.UMG_Common_Board
  if not cb or not cb.PlayTag then
    return nil, nil
  end
  local playTag = cb.PlayTag
  local img = playTag.Img_PlayTag_Bg or playTag.Img_PlayTag_Icon
  if not img or not img.OnMouseButtonDownEvent then
    return nil, nil
  end
  return img, img.OnMouseButtonDownEvent
end

function lc_NodeState_Board:TryBindStoryClickOnMainStageShell(board, mainStageShellBp)
  self._BoardForMainStage = board
  if not board.BindID_StoryClick then
    local _, mouseDownEv = self:_GetPlayTagImageMouseDownDelegate(mainStageShellBp)
    if mouseDownEv then
      board.BindID_StoryClick = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mouseDownEv, self, self._OnPlayTagMouseDown)
    end
  end
  if not board.BindID_MainStageBoardClickArea then
    local cb = mainStageShellBp and mainStageShellBp.UMG_Common_Board
    local clickArea = cb and cb.Btn_ClickArea
    if clickArea and clickArea.OnClicked then
      board.BindID_MainStageBoardClickArea = _SP.DelegateEntry:RegisterMulticastCPPDelegate(clickArea.OnClicked, self, self._OnMainStageBoardClickAreaClicked)
    end
  end
end

function lc_NodeState_Board:_OpenStorySidebarFromMainStage(board)
  if not board then
    return
  end
  if board.bInUIAnimState then
    return
  end
  board.ParentSubModule.Delegate_OpenBoardSidebar:Broadcast(nil, board.ParentSubModule.SubModuleConfig.DetailsType.Story)
end

function lc_NodeState_Board:_OnPlayTagMouseDown(DelegateID, ...)
  self:_OpenStorySidebarFromMainStage(self._BoardForMainStage)
end

function lc_NodeState_Board:_OnMainStageBoardClickAreaClicked(DelegateID)
  self:_OpenStorySidebarFromMainStage(self._BoardForMainStage)
end

function lc_NodeState_Board:OnShown(WidgetBP, WidgetIndex)
  Base.OnShown(self, WidgetBP, WidgetIndex)
  if WidgetBP then
    local commonBoard = WidgetBP.UMG_Common_Board
    if commonBoard and commonBoard.Select_Reset then
      commonBoard:PlayAnimation(commonBoard.Select_Reset)
    end
  end
end

function lc_NodeState_Board:OnHidden(WidgetIndex)
  local bp = self.WidgetBP
  if bp and WidgetIndex == self.WidgetIndex then
    local commonBoard = bp.UMG_Common_Board
    if commonBoard then
      local mapRows = lt_CSM_CBN_CaseWidgetTable.GetMappingRowsForBoardUmgType(BoardUMGTypeEnum.Board)
      for _, mrow in ipairs(mapRows) do
        if mrow.CaseWidgetTableName == "BoardSelectionImagePath" then
          local comp = mrow.CaseWidgetUMGComponentName
          if comp then
            local img = commonBoard[comp]
            if img and img.SetOpacity then
              img:SetOpacity(0)
            end
          end
          break
        end
      end
    end
  end
  Base.OnHidden(self, WidgetIndex)
end

return lc_NodeState_Board
