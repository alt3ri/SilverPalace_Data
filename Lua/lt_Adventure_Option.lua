local lt_Adventure_Option = {}

function lt_Adventure_Option:OnConstruct(parentSystem, dialogID, options)
  self.AdvContentTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdvContentTable)
  self.AdvOptionTbl_P = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPAdvOptionTable)
  self.ParentSystem = parentSystem
  self.ContentID = dialogID
  self.IsRead = false
  self.DialogType = _SP.DataManager.DataEnumTypeConfig.ContentType.Option
  self.NextContentID = 0
  self.NextDialogID = 0
  self.DialogID = dialogID
  self.Options = {}
  self.OptionSelected = -1
  self.OptionResult = nil
  for _, optionID in pairs(options) do
    local optionInfo = self.AdvOptionTbl_P[optionID]
    if optionInfo then
      local temp = {
        ID = optionInfo.ID,
        OptionTitle = optionInfo.OptionTitle,
        OptionContent = optionInfo.OptionContent or 0,
        OptionSuccessNext = optionInfo.SuccessNextContentID or 0,
        OptionFailNext = optionInfo.FailNextContentID or 0,
        OptionBattleNPC = optionInfo.BattleNPCID or 0,
        OptionIcon = optionInfo.OptionIcon
      }
      table.insert(self.Options, temp)
    end
  end
end

function lt_Adventure_Option:IsRead()
  return self.IsRead
end

function lt_Adventure_Option:MarkAsRead(optionID, optionRet)
  for k, opInfo in pairs(self.Options) do
    if opInfo.ID == optionID then
      self.OptionSelected = k
      self.OptionResult = optionRet
      self.IsRead = true
    end
  end
end

function lt_Adventure_Option:IsDialog()
  return false
end

function lt_Adventure_Option:GetDialogID()
  return self.DialogID
end

function lt_Adventure_Option:GetContentID()
  return self.ContentID
end

function lt_Adventure_Option:GetNextDialogID()
  if 0 ~= self.NextDialogID then
    return self.NextDialogID
  end
  if self.OptionResult == nil or -1 == self.OptionSelected then
    return 0
  end
  local nextContentID = 0
  if 0 == self.OptionResult then
    nextContentID = self.Options[self.OptionSelected].OptionSuccessNext
  else
    nextContentID = self.Options[self.OptionSelected].OptionFailNext
  end
  local nextContentInfo = self.AdvContentTbl_P[nextContentID]
  if nil ~= nextContentInfo and nil ~= nextContentInfo.DialogID[1] then
    self.NextDialogID = nextContentInfo.DialogID[1]
  else
    self.NextDialogID = 0
  end
  return self.NextDialogID
end

function lt_Adventure_Option:GetNextContent()
  if 0 ~= self.NextContentID then
    return self.NextContentID
  end
  if self.OptionResult == nil or -1 == self.OptionSelected then
    return 0
  end
  local nextContentID = 0
  if 0 == self.OptionResult then
    nextContentID = self.Options[self.OptionSelected].OptionSuccessNext
  elseif nil ~= self.Options[self.OptionSelected].OptionFailNext and -1 ~= self.Options[self.OptionSelected].OptionFailNext then
    nextContentID = self.Options[self.OptionSelected].OptionFailNext
  else
    nextContentID = 0
  end
  self.NextContentID = nextContentID
  return nextContentID
end

function lt_Adventure_Option:IsContentLastDialog()
  return true
end

function lt_Adventure_Option:CheckSelectedOption(optionID)
  for k, opInfo in pairs(self.Options) do
    if opInfo.ID == optionID and opInfo.OptionBattleNPC > 0 then
      self.ParentSystem:DialogAction_Battle(optionID, opInfo.OptionBattleNPC)
      return false
    end
  end
  return true
end

return lt_Adventure_Option
