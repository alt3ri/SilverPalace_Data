local SM_Common_Letter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Letter.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Letter/SMC_Common_Letter"):New()
SM_Common_Letter.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Letter/SL_Common_Letter"):New()

function SM_Common_Letter:OnConstruct(MainModuleConfig)
  self.LetterDataSystem = self:GetSubModuleSystem("LetterData")
end

function SM_Common_Letter:OnInitialize(MainModuleConfig)
end

function SM_Common_Letter:OnUnInitialize()
end

function SM_Common_Letter:OpenLetterUIFromWorldMailBox()
  local UIParam = {}
  UIParam.Source = "WorldMailBox"
  _SP.SystemFunctionController:SwitchMutexGroup("LetterUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "LetterUI", UIParam)
end

function SM_Common_Letter:OpenLetterUI(LetterID)
  local UIParam = {}
  UIParam.LetterID = LetterID
  _SP.SystemFunctionController:SwitchMutexGroup("LetterUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "LetterUI", UIParam)
end

function SM_Common_Letter:OpenLetterUIFromTaskLevelAction(LetterID)
  local UIParam = {}
  UIParam.LetterID = LetterID
  UIParam.bFromTaskLevelAction = true
  _SP.SystemFunctionController:SwitchMutexGroup("LetterUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "LetterUI", UIParam)
end

function SM_Common_Letter:IsAnyValidLetterUnRead()
  return self.LetterDataSystem:IsAnyValidLetterUnRead()
end

function SM_Common_Letter:RequestLetterGetAll()
  self.LetterDataSystem:_RequestLetterAll()
end

function SM_Common_Letter:RegisterOnLetterGetAllDelegate(luaobject, callback, ...)
  return self.LetterDataSystem:RegisterOnLetterGetAllDelegate(luaobject, callback, ...)
end

function SM_Common_Letter:UnRegisterOnLetterGetAllDelegate(bindId)
  return self.LetterDataSystem:UnRegisterOnLetterGetAllDelegate(bindId)
end

function SM_Common_Letter:RegisterOnLetterRecvDelegate(luaobject, callback, ...)
  return self.LetterDataSystem:RegisterOnLetterRecvDelegate(luaobject, callback, ...)
end

function SM_Common_Letter:UnRegisterOnLetterRecvDelegate(bindId)
  return self.LetterDataSystem:UnRegisterOnLetterRecvDelegate(bindId)
end

function SM_Common_Letter:RegisterOnLetterAllReadDelegate(luaobject, callback, ...)
  return self.LetterDataSystem:RegisterOnLetterAllReadDelegate(luaobject, callback, ...)
end

function SM_Common_Letter:UnRegisterOnLetterAllReadDelegate(bindId)
  return self.LetterDataSystem:UnRegisterOnLetterAllReadDelegate(bindId)
end

function SM_Common_Letter:RegisterOnLetterGetRewardDelegate(luaobject, callback, ...)
  return self.LetterDataSystem:RegisterOnLetterGetRewardDelegate(luaobject, callback, ...)
end

function SM_Common_Letter:UnRegisterOnLetterGetRewardDelegate(bindId)
  return self.LetterDataSystem:UnRegisterOnLetterGetRewardDelegate(bindId)
end

function SM_Common_Letter:RegisterOnLetterReplyDelegate(luaobject, callback, ...)
  return self.LetterDataSystem:RegisterOnLetterReplyDelegate(luaobject, callback, ...)
end

function SM_Common_Letter:UnRegisterOnLetterReplyDelegate(bindId)
  return self.LetterDataSystem:UnRegisterOnLetterReplyDelegate(bindId)
end

function SM_Common_Letter:RegisterOnLetterReadDelegate(luaobject, callback, ...)
  return self.LetterDataSystem:RegisterOnLetterReadDelegate(luaobject, callback, ...)
end

function SM_Common_Letter:UnRegisterOnLetterReadDelegate(bindId)
  return self.LetterDataSystem:UnRegisterOnLetterReadDelegate(bindId)
end

function SM_Common_Letter:RequestLetterMarkPageOpened()
  self.LetterDataSystem:RequestLetterMarkPageOpened()
end

function SM_Common_Letter:RequestLetterRead(LetterId)
  self.LetterDataSystem:RequestLetterRead(LetterId)
end

function SM_Common_Letter:RequestLetterReply(LetterId, ReplyOptionId, ItemIdCount)
  self.LetterDataSystem:RequestLetterReply(LetterId, ReplyOptionId, ItemIdCount)
end

function SM_Common_Letter:RequestLetterGetReward(LetterId)
  self.LetterDataSystem:RequestLetterGetReward(LetterId)
end

function SM_Common_Letter:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(error_code)
  end
end

function SM_Common_Letter:GetLetterUIInfoByLetterId(LetterId)
  return self.LetterDataSystem:GetLetterUIInfoByLetterId(LetterId)
end

function SM_Common_Letter:CheckLetterConfigExist(LetterId)
  if nil == LetterId then
    return false
  end
  local LetterRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_Letters, LetterId)
  return nil ~= LetterRow
end

function SM_Common_Letter:GetLetterDataByLetterId(LetterId)
  return self.LetterDataSystem:GetLetterDataByLetterId(LetterId)
end

function SM_Common_Letter:GetLetterIdListByCategory(LetterCategory)
  return self.LetterDataSystem:GetLetterIdListByCategory(LetterCategory)
end

function SM_Common_Letter:GetSameGroupLetterIdList(LetterId)
  return self.LetterDataSystem:GetSameGroupLetterIdList(LetterId)
end

function SM_Common_Letter:GetLetterReplyOptionDataByOptionId(ReplyOptionId)
  return self.LetterDataSystem:GetLetterReplyOptionDataByOptionId(ReplyOptionId)
end

function SM_Common_Letter:GetLetterReplyOptionListByLetterId(LetterId)
  return self.LetterDataSystem:GetLetterReplyOptionListByLetterId(LetterId)
end

function SM_Common_Letter:GetAllLetterIdListByCategory()
  return self.LetterDataSystem:GetAllLetterIdListByCategory()
end

function SM_Common_Letter:GetLetterUIInfos()
  return self.LetterDataSystem:GetLetterUIInfos()
end

function SM_Common_Letter:GetLetterData()
  return self.LetterDataSystem:GetLetterData()
end

function SM_Common_Letter:GetReplyAffinityValue()
  local TableConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_AffinityEvent, _SP.DataManager.DataEnumTypeConfig.AffinityEventType.ReplyLetter)
  return TableConfig and TableConfig.AffinityValue or 0
end

function SM_Common_Letter:GetGiftItemAffinityPreferGiftAndAffinityExp(CharacterID, ItemID)
  local AffinityModule = self:GetOtherSubModule("Affinity")
  local AffinitySystem = AffinityModule and AffinityModule:GetAffinitySystem() or nil
  local bPreferGift, AffinityExp = false, 0
  if AffinitySystem then
    bPreferGift, AffinityExp = AffinitySystem:GetCharacterGiftPreferAndAffinityExp(CharacterID, ItemID)
  end
  return bPreferGift, AffinityExp
end

function SM_Common_Letter:IsLetterFirstOpen()
  return self.LetterDataSystem.bLetterOpened == false
end

function SM_Common_Letter:NeedAutoTickSystem()
  return self.LetterDataSystem:DoesLetterDelayTimerNeedTick()
end

return SM_Common_Letter
