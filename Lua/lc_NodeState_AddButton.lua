local Base = require("Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")
local lc_NodeState_AddButton = _SP.MakeClass("/Module/CommonSubModule/SubModule_ClueBoardNew/Controller/lc_NodeStateBase")

function lc_NodeState_AddButton:OnAddBtnPresentationFromLayout(WidgetBP, board, AddBtnID)
  self:ApplyAddBtnPresentation(board, AddBtnID)
end

function lc_NodeState_AddButton:ApplyAddBtnPresentation(board, AddBtnID)
  self._BoardForAddBtn = board
  self._AddBtnId = AddBtnID
  local AddBtnWidget = self.WidgetBP
  if not AddBtnWidget then
    return
  end
  local bInDragClue = board and board.IsInDragClue and board:IsInDragClue()
  if bInDragClue then
    local bSelected = board.IsDragClueSelectedAddBtn and board:IsDragClueSelectedAddBtn(AddBtnID)
    if bSelected then
      if AddBtnWidget.IsAnimationPlaying and AddBtnWidget.Btn_Back_In and AddBtnWidget:IsAnimationPlaying(AddBtnWidget.Btn_Back_In) then
        _SP.Logger.LogFormat("[CBN_AddBtn_Anim] ApplyAddBtnPresentation \230\138\152\229\143\160\230\137\147\230\150\173\232\191\155\232\161\140\228\184\173\231\154\132 Btn_Back_In AddBtnID=%d NodeName=%s", AddBtnID, tostring(self.NodeName or "?"))
      end
      AddBtnWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      board.AddBtnMap[AddBtnID] = AddBtnWidget
      _SP.Logger.LogFormat("[CBN_AddBtn_Diff] ApplyAddBtnPresentation \230\139\150\230\139\189\230\128\129\228\191\157\230\140\129\233\154\144\232\151\143 AddBtnID=%d \230\167\189NodeName=%s WidgetType=%s", AddBtnID, tostring(self.NodeName or "?"), tostring(self.WidgetType or "?"))
    else
      AddBtnWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      board.AddBtnMap[AddBtnID] = AddBtnWidget
      _SP.Logger.LogFormat("[CBN_AddBtn_Diff] ApplyAddBtnPresentation \230\139\150\230\139\189\230\128\129\228\191\157\230\140\129\229\143\175\232\167\129 AddBtnID=%d \230\167\189NodeName=%s WidgetType=%s", AddBtnID, tostring(self.NodeName or "?"), tostring(self.WidgetType or "?"))
    end
  else
    AddBtnWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if AddBtnWidget.Common_In then
      AddBtnWidget:PlayAnimation(AddBtnWidget.Common_In)
    end
    board.AddBtnMap[AddBtnID] = AddBtnWidget
    _SP.Logger.LogFormat("[CBN_AddBtn_Diff] ApplyAddBtnPresentation \229\183\178\230\179\168\229\134\140 AddBtnID=%d into AddBtnMap, \230\167\189NodeName=%s WidgetType=%s", AddBtnID, tostring(self.NodeName or "?"), tostring(self.WidgetType or "?"))
  end
  if not self._AddBtnEventBinds then
    self._AddBtnEventBinds = {}
    self._AddBtnEventBinds.OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(AddBtnWidget.Btn_ClickArea.OnClicked, self, self.OnAddBtnClicked, AddBtnID)
    self._AddBtnEventBinds.Hovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(AddBtnWidget.Btn_ClickArea.OnHovered, self, self.OnAddBtnHovered, AddBtnWidget, AddBtnID)
    self._AddBtnEventBinds.UnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(AddBtnWidget.Btn_ClickArea.OnUnhovered, self, self.OnAddBtnUnHovered, AddBtnWidget, AddBtnID)
    self._AddBtnEventBinds.Pressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(AddBtnWidget.Btn_ClickArea.OnPressed, self, self.OnAddBtnPressed, AddBtnWidget, AddBtnID)
    self._AddBtnEventBinds.Released = _SP.DelegateEntry:RegisterMulticastCPPDelegate(AddBtnWidget.Btn_ClickArea.OnReleased, self, self.OnAddBtnReleased, AddBtnWidget)
  end
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] InitSingleAddBtn - \229\136\157\229\167\139\229\140\150AddBtn: %d", AddBtnID)
end

function lc_NodeState_AddButton:OnAddBtnClicked(DelegateID, AddBtnID)
  local board = self._BoardForAddBtn
  if not board then
    return
  end
  if board.bInUIAnimState then
    return
  end
  if AddBtnID then
    _SP.Logger.LogFormat("[CBN_AddBtn_Diff] OnAddBtnClicked - AddBtn\232\162\171\231\130\185\229\135\187: %d", AddBtnID)
    board:_SetSelectedAddBtn(AddBtnID)
    board.ParentSubModule.Delegate_AddBtnSelected:Broadcast(AddBtnID)
  end
end

function lc_NodeState_AddButton:OnAddBtnHovered(DelegateID, AddBtnWidget, AddBtnID)
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] OnAddBtnHovered - AddBtn\230\130\172\230\181\174: %d", AddBtnID)
  AddBtnWidget:PlayAnimation(AddBtnWidget.Hover)
end

function lc_NodeState_AddButton:OnAddBtnUnHovered(DelegateID, AddBtnWidget, AddBtnID)
  _SP.Logger.LogFormat("[CBN_ClueBoardDynamic] OnAddBtnUnHovered - AddBtn\233\157\158\230\130\172\230\181\174: %d", AddBtnID)
  AddBtnWidget:PlayAnimation(AddBtnWidget.Hover, 0, 1, 1)
end

function lc_NodeState_AddButton:OnAddBtnPressed(DelegateID, AddBtnWidget, AddBtnID)
  AddBtnWidget:PlayAnimation(AddBtnWidget.Click)
end

function lc_NodeState_AddButton:OnAddBtnReleased(DelegateID, AddBtnWidget)
  AddBtnWidget:PlayAnimationReverse(AddBtnWidget.Click)
end

function lc_NodeState_AddButton:UnbindAddBtnCppDelegates()
  if self._AddBtnEventBinds then
    for _, BindID in pairs(self._AddBtnEventBinds) do
      if BindID then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
      end
    end
    self._AddBtnEventBinds = nil
  end
end

function lc_NodeState_AddButton:UnbindBoardNodePresentationBinds()
  self:UnbindAddBtnCppDelegates()
  self._BoardForAddBtn = nil
  self._AddBtnId = nil
  Base.UnbindBoardNodePresentationBinds(self)
end

return lc_NodeState_AddButton
