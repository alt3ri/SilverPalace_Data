local s_CSM_UIC_CommonUIControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_CommonUIControl:OnConstruct()
  self.bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.bindid_LeaveState = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.bindid_StateChange = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
end

function s_CSM_UIC_CommonUIControl:OnInitialize()
  self.ParentSubModule:OpenWidget("UMG_CommonUIController")
  local list = {}
  list.ResourceGain = {
    showTbl = {
      [UE.EWorldState.EWS_Normal] = 1,
      [UE.EWorldState.EWS_Fight] = 1
    }
  }
  list.Dialogue = {
    showTbl = {
      [UE.EWorldState.EWS_Normal] = 1,
      [UE.EWorldState.EWS_Fight] = 1,
      [UE.EWorldState.EWS_Dialogue] = 1
    }
  }
  list.SmallMap = {
    showTbl = {
      [UE.EWorldState.EWS_Normal] = 1
    }
  }
  list.Task = {
    showTbl = {
      [UE.EWorldState.EWS_Normal] = 1
    }
  }
  list.Interact = {
    showTbl = {
      [UE.EWorldState.EWS_Normal] = 1
    }
  }
  list.Actions = {
    showTbl = {
      [UE.EWorldState.EWS_Normal] = 1
    }
  }
  list.Ride = {
    showTbl = {
      [UE.EWorldState.EWS_Normal] = 1
    }
  }
  list.Excute = {
    showTbl = {
      [UE.EWorldState.EWS_Fight] = 1
    }
  }
  list.BossInfo = {
    showTbl = {
      [UE.EWorldState.EWS_Fight] = 1
    }
  }
  list.Focus = {
    showTbl = {
      [UE.EWorldState.EWS_Focus] = 1
    }
  }
  list.Die = {
    showTbl = {
      [UE.EWorldState.EWS_Die] = 1
    }
  }
  list.Expose = {
    showTbl = {
      [UE.EWorldState.EWS_Focus] = 1
    }
  }
  list.PlayerAttr = {
    showTbl = {
      [UE.EWorldState.EWS_Normal] = 1,
      [UE.EWorldState.EWS_Fight] = 1
    }
  }
  list.SkillButton = {
    showTbl = {
      [UE.EWorldState.EWS_Fight] = 1
    }
  }
  list.AttackBtn = {
    showTbl = {
      [UE.EWorldState.EWS_Fight] = 1
    }
  }
  list.HeadList = {
    showTbl = {
      [UE.EWorldState.EWS_Normal] = 1,
      [UE.EWorldState.EWS_Fight] = 1
    }
  }
  self.map_canvasShowStates = list
end

function s_CSM_UIC_CommonUIControl:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.bindid_EnterState)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.bindid_LeaveState)
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.bindid_StateChange)
end

function s_CSM_UIC_CommonUIControl:OnMainLevelSwitchStateChange()
end

function s_CSM_UIC_CommonUIControl:OnEnterWorldState(fromState, toState)
end

function s_CSM_UIC_CommonUIControl:AddWidgetToCanvas(widget, canvasName)
  local w = self.ParentSubModule:GetViewModel():GetWidgetBlueprintObject("UMG_CommonUIController")
  if not w then
    return
  end
  local canvas = w["CanvasPanel_" .. canvasName]
  if not canvas then
    return
  end
  if not widget then
    return
  end
  _SP.UIUtil.AddFullChildToCanvas(widget, canvas)
end

function s_CSM_UIC_CommonUIControl:GetShowCanvasList()
  return self.map_canvasShowStates
end

function s_CSM_UIC_CommonUIControl:OnLeaveWorldState(fromState, toState)
end

return s_CSM_UIC_CommonUIControl
