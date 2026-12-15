local SM_Common_Dealer = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Dealer.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Dealer/SMC_Common_Dealer"):New()
SM_Common_Dealer.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Dealer/SL_Common_Dealer"):New()

function SM_Common_Dealer:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("SM_Common_Dealer:OnInitialize")
end

function SM_Common_Dealer:OnUnInitialize()
  _SP.Logger.Log("SM_Common_Dealer:OnUnInitialize")
end

function SM_Common_Dealer:NeedAutoTickSystem()
  return true
end

function SM_Common_Dealer:EnterDealer()
  self.SubSystems.DealerSystem:EnterDealer()
end

function SM_Common_Dealer:LeaveDealer()
  self.SubSystems.DealerSystem:LeaveDealer()
end

function SM_Common_Dealer:ResetCamera()
  self.SubSystems.DealerSystem:ResetCamera()
end

function SM_Common_Dealer:ExecuteStageCommand(CommandName)
  self.SubSystems.DealerSystem:ExecuteStageCommand(CommandName)
end

function SM_Common_Dealer:OnHoldCard()
  self.SubSystems.DealerSystem:ExecuteCommand(self.SubModuleConfig.CommandEvents.HoldCard)
end

function SM_Common_Dealer:OnDealCard()
  self.SubSystems.DealerSystem:ExecuteCommand(self.SubModuleConfig.CommandEvents.DealCard)
end

function SM_Common_Dealer:WinCard()
  self.SubSystems.DealerSystem:ExecuteCommand(self.SubModuleConfig.CommandEvents.WinCard)
end

function SM_Common_Dealer:DefeatCard()
  self.SubSystems.DealerSystem:ExecuteCommand(self.SubModuleConfig.CommandEvents.DefeatCard)
end

function SM_Common_Dealer:ResetAnim()
  self.SubSystems.DealerSystem:ExecuteCommand(self.SubModuleConfig.CommandEvents.ResetAnim)
end

function SM_Common_Dealer:EnterObserve()
  return self.SubSystems.DealerCameraSystem:EnterObserve()
end

function SM_Common_Dealer:ExitObserve()
  return self.SubSystems.DealerCameraSystem:ExitObserve()
end

function SM_Common_Dealer:OnZoomButtonPress()
  return self.SubSystems.DealerCameraSystem:ZoomPress()
end

function SM_Common_Dealer:OnZoomButtonRelease()
  return self.SubSystems.DealerCameraSystem:ZoomRelease()
end

function SM_Common_Dealer:OnPressMoveKey(Vect2D)
  return self.SubSystems.DealerCameraSystem:OnPressMoveKey(Vect2D)
end

function SM_Common_Dealer:OnHoldMoveKey(Vect2D)
  return self.SubSystems.DealerCameraSystem:OnHoldMoveKey(Vect2D)
end

function SM_Common_Dealer:OnReleaseMoveKey(Vect2D)
  return self.SubSystems.DealerCameraSystem:OnReleaseMoveKey(Vect2D)
end

function SM_Common_Dealer:SetCameraWave(Vect2D)
  return self.SubSystems.DealerCameraSystem:SetCameraWave(Vect2D)
end

function SM_Common_Dealer:SetFixedState()
  return self.SubSystems.DealerCameraSystem:SetFixedState()
end

return SM_Common_Dealer
