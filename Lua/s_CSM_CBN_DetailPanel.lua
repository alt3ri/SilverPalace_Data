local e_CBN_DetailMountContext = {FormalShell = 1, DragUI = 2}
local s_CSM_CBN_DetailPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CBN_DetailPanel:OnConstruct()
  self.eMountContext = e_CBN_DetailMountContext
  self.WidgetName = "UMG_ClueBoardNew_DetailPanel"
  self.bVisible = false
  self.CurDetailsType = nil
  self.CurID = nil
  self.MountedHost = nil
  self.MountedContext = nil
  self.Delegate_PublishClicked = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._CachedCtrl = nil
  self._bMounted = false
  self._CachedContextId = nil
  self.CaseModule = self:GetOtherSubModule("CaseModule")
  self.CaseSys = self.CaseModule and self.CaseModule.SubSystems.Case or nil
end

function s_CSM_CBN_DetailPanel:OnInitialize()
  if self.CaseModule and self.CaseModule.Delegate_CaseUpdate then
    self.BindID_CaseUpdate = self.CaseModule.Delegate_CaseUpdate:Register(self, self.OnCaseUpdateForCloseSidebar)
  end
  if self.CaseModule and self.CaseModule.Delegate_OnCaseClueUnPut then
    self.BindID_OnCaseClueUnPut = self.CaseModule.Delegate_OnCaseClueUnPut:Register(self, self._OnCaseClueUnPut)
  end
end

function s_CSM_CBN_DetailPanel:OnUnInitialize()
  if self.BindID_CaseUpdate then
    if self.CaseModule and self.CaseModule.Delegate_CaseUpdate then
      self.CaseModule.Delegate_CaseUpdate:UnRegister(self.BindID_CaseUpdate)
    end
    self.BindID_CaseUpdate = nil
  end
  if self.BindID_OnCaseClueUnPut then
    if self.CaseModule and self.CaseModule.Delegate_OnCaseClueUnPut then
      self.CaseModule.Delegate_OnCaseClueUnPut:UnRegister(self.BindID_OnCaseClueUnPut)
    end
    self.BindID_OnCaseClueUnPut = nil
  end
  self:Hide()
  self.MountedHost = nil
  self.MountedContext = nil
  self.CurDetailsType = nil
  self.CurID = nil
  self._CachedCtrl = nil
  self._bMounted = false
  self._CachedContextId = nil
end

function s_CSM_CBN_DetailPanel:_GetDetailController()
  if self._CachedCtrl and self._CachedCtrl.WidgetBP then
    return self._CachedCtrl
  end
  local vm = self.ParentSubModule:GetViewModel()
  local ctrl = vm:GetWidgetLuaObject(self.WidgetName)
  self._CachedCtrl = ctrl
  return ctrl
end

function s_CSM_CBN_DetailPanel:_DetachFromHost(host)
  if host and host.ClearChildren then
    host:ClearChildren()
  end
end

function s_CSM_CBN_DetailPanel:_AttachToHost(host)
  local ctrl = self:_GetDetailController()
  if not (host and host.AddChild and ctrl) or not ctrl.WidgetBP then
    return false
  end
  host:AddChild(ctrl.WidgetBP)
  return true
end

function s_CSM_CBN_DetailPanel:SetMountHost(hostNameSlot, context)
  local prev = self.MountedHost
  self.MountedHost = hostNameSlot
  self.MountedContext = context
  if prev and prev ~= hostNameSlot then
    self:_DetachFromHost(prev)
  end
  if prev ~= hostNameSlot then
    self._bMounted = false
  end
end

function s_CSM_CBN_DetailPanel:EnsureMounted()
  if not self.MountedHost then
    _SP.Logger.LogWarn("s_CSM_CBN_DetailPanel:EnsureMounted - host is nil")
    return false
  end
  if self._bMounted then
    return true
  end
  self:_DetachFromHost(self.MountedHost)
  local ok = self:_AttachToHost(self.MountedHost)
  self._bMounted = ok and true or false
  return ok
end

function s_CSM_CBN_DetailPanel:Show()
  local contextId = self.MountedContext == e_CBN_DetailMountContext.DragUI and 1 or 0
  if contextId ~= self._CachedContextId then
    local ctrl = self:_GetDetailController()
    if ctrl and ctrl.WidgetBP then
      if self.bVisible then
        _SP.UIManager:SetNavigationContextId(ctrl.WidgetBP, contextId, self.MountedContext ~= e_CBN_DetailMountContext.DragUI)
      else
        _SP.UIManager:ForceSetNavigationContextId(ctrl.WidgetBP, contextId)
      end
      _SP.Logger.LogFormat("s_CSM_CBN_DetailPanel:Show - contextId=%d, bVisible=%s", contextId, tostring(self.bVisible))
    end
    self._CachedContextId = contextId
  end
  if self.bVisible then
    return
  end
  self.ParentSubModule:OpenWidget(self.WidgetName)
  self.bVisible = true
end

function s_CSM_CBN_DetailPanel:Hide()
  if not self.bVisible then
    return
  end
  self.ParentSubModule:CloseWidget(self.WidgetName)
  self.bVisible = false
  self._bMounted = false
  if self.MountedContext ~= e_CBN_DetailMountContext.DragUI then
    local vm = self.ParentSubModule:GetViewModel()
    local panelCtrl = vm and vm:GetWidgetLuaObject("UMG_ClueBoardNew_Panel") or nil
    if panelCtrl and panelCtrl.FSM and panelCtrl.FSM.CurrentStateType == panelCtrl.StateType.Sidebar then
      panelCtrl.FSM:ChangeState(panelCtrl.StateType.UIOp)
    end
  end
  if self.MountedContext ~= e_CBN_DetailMountContext.DragUI then
    local vm = self.ParentSubModule:GetViewModel()
    local panelCtrl = vm and vm:GetWidgetLuaObject("UMG_ClueBoardNew_Panel") or nil
    local boardCtrl = panelCtrl and panelCtrl.BoardController
    if boardCtrl and boardCtrl.ClearNodeSelected then
      boardCtrl:ClearNodeSelected()
    end
  end
  if self.MountedContext ~= e_CBN_DetailMountContext.DragUI and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and self.CurDetailsType then
    local vm = self.ParentSubModule:GetViewModel()
    local panelCtrl = vm and vm:GetWidgetLuaObject("UMG_ClueBoardNew_Panel") or nil
    local boardCtrl = panelCtrl and panelCtrl.BoardController
    if boardCtrl and boardCtrl.GamepadNavigation then
      local nodeID
      local dt = self.ParentSubModule.SubModuleConfig.DetailsType
      if self.CurDetailsType == dt.Clue then
        nodeID = boardCtrl:_GetNodeByClueID(self.CurID)
      elseif self.CurDetailsType == dt.Conclusion or self.CurDetailsType == dt.Ending then
        nodeID = boardCtrl:_GetNodeByConclusionID(self.CurID)
      elseif self.CurDetailsType == dt.Story then
        nodeID = 0
      end
      if nodeID then
        _SP.Logger.LogFormat("[CBN_GamepadNav][Focus] DetailPanel:Hide -> SetFocusToNode nodeID=%d", nodeID)
        boardCtrl.GamepadNavigation:SetFocusToNode(nodeID)
      end
    end
  end
end

function s_CSM_CBN_DetailPanel:HideForReopen()
  self.ParentSubModule:CloseWidget(self.WidgetName)
  self.bVisible = false
  self._bMounted = false
  local ctrl = self:_GetDetailController()
  if ctrl and ctrl.FinishCommonOutNow then
    ctrl:FinishCommonOutNow()
  end
end

function s_CSM_CBN_DetailPanel:ApplyDetails(detailsType, id)
  self.CurDetailsType = detailsType
  self.CurID = id
  local ctrl = self:_GetDetailController()
  ctrl:SetDetails(detailsType, id)
end

function s_CSM_CBN_DetailPanel:OpenDetail(detailsType, id, hostNameSlot, context)
  if self.bVisible and self.CurDetailsType == detailsType and self.CurID == id then
    return
  end
  if hostNameSlot then
    self:SetMountHost(hostNameSlot, context or self.MountedContext or e_CBN_DetailMountContext.FormalShell)
  end
  self:EnsureMounted()
  self:Show()
  self:ApplyDetails(detailsType, id)
end

function s_CSM_CBN_DetailPanel:OpenClueDetail(clueID, hostNameSlot, context)
  local detailsType = self.ParentSubModule.SubModuleConfig.DetailsType.Clue
  self:OpenDetail(detailsType, clueID, hostNameSlot, context)
end

function s_CSM_CBN_DetailPanel:RequestUnPutClue(clueID)
  if not clueID then
    _SP.Logger.LogWarn("[CBN_ClueUndo] RequestUnPutClue clueID nil")
    return
  end
  if self.CaseSys and self.CaseSys.ReqUnPutClueOnBoard then
    _SP.Logger.LogFormat("[CBN_ClueUndo] RequestUnPutClue \229\136\134\229\143\145\230\146\164\228\184\139\232\175\183\230\177\130 ClueID=%d", clueID)
    self.CaseSys:ReqUnPutClueOnBoard(clueID)
  else
    _SP.Logger.LogWarn("[CBN_ClueUndo] RequestUnPutClue CaseSys \231\188\186\229\164\177, \230\151\160\230\179\149\229\143\145\232\175\183\230\177\130 ClueID=%d", clueID)
  end
end

function s_CSM_CBN_DetailPanel:OnPublishClicked()
  local PopupSystem = self:GetOtherSubModule("Popup")
  if not PopupSystem then
    _SP.Logger.LogWarn("s_CSM_CBN_DetailPanel : Popup is nil")
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1755100029)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1755100031)
  args.confirmCallBack = self.ReqPublishCase
  args.cancelCallBack = self.CancelPublish
  args.isNotShowClose = true
  args.luaObject = self
  PopupSystem:OnOpenDialog(args)
end

function s_CSM_CBN_DetailPanel:CancelPublish()
end

function s_CSM_CBN_DetailPanel:ReqPublishCase()
  if self.CaseSys then
    self.CaseSys:ReqPublishCase(self.ParentSubModule:GetCurrentCaseID() or 0)
  end
end

function s_CSM_CBN_DetailPanel:OnCaseUpdateForCloseSidebar(CaseID)
  local dt = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.DetailsType or nil
  if not dt or self.CurDetailsType ~= dt.Ending then
    return
  end
  local curCaseID = self.ParentSubModule:GetCurrentCaseID()
  if CaseID ~= curCaseID then
    return
  end
  self:Hide()
end

function s_CSM_CBN_DetailPanel:OpenConclusionDetail(conclusionID, hostNameSlot, context)
  local detailsType = self.ParentSubModule.SubModuleConfig.DetailsType.Conclusion
  self:OpenDetail(detailsType, conclusionID, hostNameSlot, context)
end

function s_CSM_CBN_DetailPanel:OpenEndingDetail(conclusionID, hostNameSlot, context)
  local detailsType = self.ParentSubModule.SubModuleConfig.DetailsType.Ending
  self:OpenDetail(detailsType, conclusionID, hostNameSlot, context)
end

function s_CSM_CBN_DetailPanel:OpenStoryDetail(storyID, hostNameSlot, context)
  local detailsType = self.ParentSubModule.SubModuleConfig.DetailsType.Story
  local id = storyID
  id = id or self.ParentSubModule:GetCurrentCaseID() or 0
  self:OpenDetail(detailsType, id, hostNameSlot, context)
end

function s_CSM_CBN_DetailPanel:_OnCaseClueUnPut(CaseID, ClueID)
  if not ClueID then
    return
  end
  local curCaseID = self.ParentSubModule:GetCurrentCaseID()
  if CaseID ~= curCaseID then
    return
  end
  _SP.Logger.LogFormat("[CBN_ClueUndo] _OnCaseClueUnPut CaseID=%d ClueID=%d -> \232\191\155\229\133\165\230\139\150\230\139\189\230\128\129", CaseID, ClueID)
  local dt = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.DetailsType or nil
  if dt and self.CurDetailsType == dt.Clue and self.CurID == ClueID then
    self:Hide()
  end
  local vm = self.ParentSubModule:GetViewModel()
  local panelCtrl = vm and vm:GetWidgetLuaObject("UMG_ClueBoardNew_Panel") or nil
  local dragSys = self.ParentSubModule and self.ParentSubModule.GetSubModuleSystem and self.ParentSubModule:GetSubModuleSystem("ClueDrag") or nil
  local addBtnID = dragSys and dragSys.GetVisibleAddBtnIdForClue and dragSys:GetVisibleAddBtnIdForClue(ClueID) or nil
  _SP.Logger.LogFormat("[CBN_ClueUndo] _OnCaseClueUnPut \229\143\141\230\159\165\229\143\175\232\167\129AddBtnID=%s CaseID=%d ClueID=%d", tostring(addBtnID), CaseID, ClueID)
  if panelCtrl then
    local bc0 = panelCtrl.BoardController
    if addBtnID and bc0 and bc0.AddBtnMap and not bc0.AddBtnMap[addBtnID] then
      local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
      local nodeId = AddButtonTable and AddButtonTable[addBtnID] and tonumber(AddButtonTable[addBtnID].NodeID)
      if nodeId and nodeId > 0 then
        for registeredID, _ in pairs(bc0.AddBtnMap) do
          local rRow = AddButtonTable and AddButtonTable[registeredID]
          if rRow and tonumber(rRow.NodeID) == nodeId then
            _SP.Logger.LogFormat("[CBN_ClueUndo] _OnCaseClueUnPut \229\143\141\230\159\165\229\136\134\230\148\175\230\156\170\230\179\168\229\134\140 AddBtnID=%d -> \229\155\158\232\144\189\229\144\140Node\229\183\178\230\179\168\229\134\140 %d", addBtnID, registeredID)
            addBtnID = registeredID
            break
          end
        end
      end
    end
    panelCtrl:SetActiveDragAddBtnID(addBtnID)
    if addBtnID and dragSys and dragSys.SetSelectedAddBtn then
      dragSys:SetSelectedAddBtn(addBtnID)
    end
    panelCtrl:SetRecallEnterDrag(true)
    if addBtnID and bc0 then
      bc0:PlayAddBtnAnimOut(addBtnID)
    end
    local wbp = bc0 and bc0.AddBtnMap and bc0.AddBtnMap[addBtnID] or nil
    _SP.Logger.LogFormat("[CBN_ClueUndo] _OnCaseClueUnPut \230\146\164\228\184\139\232\191\155\229\133\165\230\139\150\230\139\189\230\128\129\229\137\141 AddBtnID=%s AddBtnMapWidget=%s \229\143\175\232\167\129\230\128\167=%s", tostring(addBtnID), wbp and "\230\156\137" or "nil", wbp and wbp.GetVisibility and tostring(wbp:GetVisibility()) or "?")
    if panelCtrl.FSM and panelCtrl.StateType and panelCtrl.FSM.CurrentStateType ~= panelCtrl.StateType.DragClue then
      panelCtrl.FSM:ChangeState(panelCtrl.StateType.DragClue)
      _SP.Logger.LogFormat("[CBN_ClueUndo] _OnCaseClueUnPut \229\136\135\232\135\179 DragClue \230\136\144\229\138\159 CaseID=%d ClueID=%d", CaseID, ClueID)
    else
      _SP.Logger.LogFormat("[CBN_ClueUndo] _OnCaseClueUnPut \229\183\178\229\156\168 DragClue \230\136\150\231\138\182\230\128\129\230\156\186\231\188\186\229\164\177(CurrentState=%s), \232\183\179\232\191\135 ChangeState", panelCtrl.FSM and tostring(panelCtrl.FSM.CurrentStateType) or "FSM nil")
    end
  else
    _SP.Logger.LogWarn("[CBN_ClueUndo] _OnCaseClueUnPut PanelCtrl \230\156\170\230\137\190\229\136\176, \230\151\160\230\179\149\232\191\155\229\133\165\230\139\150\230\139\189\230\128\129 CaseID=%d ClueID=%d", CaseID, ClueID)
  end
end

s_CSM_CBN_DetailPanel.eMountContext = e_CBN_DetailMountContext
return s_CSM_CBN_DetailPanel
