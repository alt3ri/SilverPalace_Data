local SM_BW_Expose = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_Expose.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Expose/SMC_BW_Expose"):New()
SM_BW_Expose.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Expose/SL_BW_Expose"):New()

function SM_BW_Expose:OnConstruct(MainModuleConfig)
  self.ObserveConstConfigTable = {}
  self:InitObserveConfigTable()
  self.OnObserveBarShow_Event = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnObserveBarHide_Event = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MultiCastDelegate_OnObserveUIStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_BW_Expose:OnInitialize(MainModuleConfig)
  self.ExposeObserveUIModule = self:GetOtherSubModule("ExposeObserveUI")
  self.ExposeSystem = self:GetSubModuleSystem("Expose")
end

function SM_BW_Expose:OnUnInitialize()
end

function SM_BW_Expose:GetEnterBattleConfigID(InTargetHumanFlowID)
  return self.ExposeSystem:GetEnterBattleConfigID(InTargetHumanFlowID)
end

function SM_BW_Expose:StartObserveBar()
  _SP.Logger.Log("SM_BW_Expose:StartObserveBar")
  self.OnObserveBarShow_Event:Broadcast()
end

function SM_BW_Expose:EndObserveBar()
  _SP.Logger.Log("SM_BW_Expose:EndObserveBar")
  self.OnObserveBarHide_Event:Broadcast()
end

function SM_BW_Expose:StartObserve(NPCInstanceID, NPCType)
  self.ExposeSystem:StartObserve(NPCInstanceID, NPCType)
  self.MultiCastDelegate_OnObserveUIStateChange:Broadcast(true)
end

function SM_BW_Expose:ObserveTick(DeltaTime)
  self.ExposeSystem:ObserveTick(DeltaTime)
  self.ExposeObserveUIModule:ObserveUITick(DeltaTime)
end

function SM_BW_Expose:EndObserve()
  self.MultiCastDelegate_OnObserveUIStateChange:Broadcast(false)
  self.ExposeSystem:EndObserve()
end

function SM_BW_Expose:RemoveObserveInfo(HumanFlowID)
  self.ExposeSystem:RemoveObserveInfo(HumanFlowID)
end

function SM_BW_Expose:InitObserveConfigTable()
end

function SM_BW_Expose:FindObserveConstConfig(Key)
  local value = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ObserveConfig, Key)
  return tonumber(value)
end

function SM_BW_Expose:NeedAutoTickSystem()
  return true
end

return SM_BW_Expose
