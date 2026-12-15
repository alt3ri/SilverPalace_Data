local lt_CSM_N_NewspaperData = {}

local function IsPositiveInteger(Value)
  return type(Value) == "number" and Value > 0 and 0 == Value % 1
end

local function IsNonNegativeInteger(Value)
  return type(Value) == "number" and Value >= 0 and 0 == Value % 1
end

local function IsDenseArray(Values)
  if type(Values) ~= "table" then
    return false
  end
  local Count = 0
  local MaxIndex = 0
  for Index in pairs(Values) do
    if not IsPositiveInteger(Index) then
      return false
    end
    Count = Count + 1
    if Index > MaxIndex then
      MaxIndex = Index
    end
  end
  return Count == MaxIndex
end

function lt_CSM_N_NewspaperData:OnConstruct(Config)
  self.Config = Config
  self:ReloadConfig()
end

function lt_CSM_N_NewspaperData:ReloadConfig()
  local DataManager = _SP.DataManager
  local TableType = DataManager.DBConfig.TableType
  local Tables = self.Config.Tables
  self.PConstByKey = {}
  self.PMessageByID = {}
  self.CConstByKey = {}
  self.CMessageByID = {}
  self.SourceByID = {}
  self.TagByID = {}
  self.MessagePicSlotSet = {}
  self.MessagePicSlots = {}
  self.GreenCommentByTagLevel = {}
  self.FeedbackByTag = {}
  self.FeedbackByID = {}
  self.ConfigValidationErrors = {}
  self:_IndexConstTable(DataManager:GetTable(TableType[Tables.PublicConst]), self.PConstByKey, Tables.PublicConst)
  self:_IndexMessageTable(DataManager:GetTable(TableType[Tables.PublicMessage]), self.PMessageByID, Tables.PublicMessage)
  self:_IndexConstTable(DataManager:GetTable(TableType[Tables.ClientConst]), self.CConstByKey, Tables.ClientConst)
  self:_IndexMessageTable(DataManager:GetTable(TableType[Tables.ClientMessage]), self.CMessageByID, Tables.ClientMessage)
  self:_IndexSourceTable(DataManager:GetTable(TableType[Tables.Source]))
  self:_IndexTagTable(DataManager:GetTable(TableType[Tables.Tag]))
  self:_IndexGreenCommentTable(DataManager:GetTable(TableType[Tables.GreenComment]))
  self:_IndexFeedbackTable(DataManager:GetTable(TableType[Tables.PublishFeedback]))
  self._IndexValidationErrors = _SP.DeepCopyTable(self.ConfigValidationErrors, {})
  self:ValidateConfig()
end

function lt_CSM_N_NewspaperData:_AddValidationError(Message)
  self.ConfigValidationErrors[#self.ConfigValidationErrors + 1] = Message
end

function lt_CSM_N_NewspaperData:_IndexConstTable(Rows, Target, TableName)
  if type(Rows) ~= "table" then
    self:_AddValidationError(string.format("%s table is missing", TableName))
    return
  end
  local SeenIDs = {}
  for _, Row in pairs(Rows) do
    if type(Row) == "table" and "string" == type(Row.Key) and Row.Key ~= "" then
      if not IsPositiveInteger(Row.ID) then
        self:_AddValidationError(string.format("%s key %s has an invalid ID", TableName, Row.Key))
      elseif SeenIDs[Row.ID] then
        self:_AddValidationError(string.format("%s has duplicated ID %s", TableName, tostring(Row.ID)))
      else
        SeenIDs[Row.ID] = true
      end
      if "string" ~= type(Row.Value) then
        self:_AddValidationError(string.format("%s key %s has a non-string Value", TableName, Row.Key))
      end
      if Target[Row.Key] ~= nil then
        self:_AddValidationError(string.format("%s has duplicated key %s", TableName, Row.Key))
      else
        Target[Row.Key] = Row
      end
    else
      self:_AddValidationError(string.format("%s has a row without a valid key", TableName))
    end
  end
end

function lt_CSM_N_NewspaperData:_IndexMessageTable(Rows, Target, TableName)
  if type(Rows) ~= "table" then
    self:_AddValidationError(string.format("%s table is missing", TableName))
    return
  end
  for ID, Row in pairs(Rows) do
    if type(Row) == "table" and IsPositiveInteger(Row.ID) then
      if Target[Row.ID] ~= nil then
        self:_AddValidationError(string.format("%s has duplicated ID %s", TableName, tostring(Row.ID)))
      else
        Target[Row.ID] = Row
      end
      if type(ID) == "number" and ID ~= Row.ID then
        self:_AddValidationError(string.format("%s row key/ID mismatch: %s/%s", TableName, tostring(ID), tostring(Row.ID)))
      end
    else
      self:_AddValidationError(string.format("%s has a row without a valid ID", TableName))
    end
  end
end

function lt_CSM_N_NewspaperData:_IndexSourceTable(Rows)
  local TableName = self.Config.Tables.Source
  local SourceTypeEnum = _SP.DataManager.DataEnumTypeConfig.NewspaperSourceType
  if type(Rows) ~= "table" then
    self:_AddValidationError(string.format("%s table is missing", TableName))
    return
  end
  for ID, Row in pairs(Rows) do
    if type(Row) == "table" and IsNonNegativeInteger(Row.ID) then
      if self.SourceByID[Row.ID] ~= nil then
        self:_AddValidationError(string.format("%s has duplicated ID %s", TableName, tostring(Row.ID)))
      else
        self.SourceByID[Row.ID] = Row
      end
      if type(ID) == "number" and ID ~= Row.ID then
        self:_AddValidationError(string.format("%s row key/ID mismatch: %s/%s", TableName, tostring(ID), tostring(Row.ID)))
      end
      local bKnownSourceType = false
      for _, SourceTypeID in pairs(SourceTypeEnum) do
        if SourceTypeID == Row.ID then
          bKnownSourceType = true
          break
        end
      end
      if not bKnownSourceType then
        self:_AddValidationError(string.format("%s ID %s is not a NewspaperSourceType", TableName, tostring(Row.ID)))
      end
      if "string" ~= type(Row.MessageBgPath) or Row.MessageBgPath == "" then
        self:_AddValidationError(string.format("%s ID %s has no message background path", TableName, tostring(Row.ID)))
      end
    else
      self:_AddValidationError(string.format("%s has a row with an invalid ID", TableName))
    end
  end
end

function lt_CSM_N_NewspaperData:_IndexTagTable(Rows)
  local TableName = self.Config.Tables.Tag
  if type(Rows) ~= "table" then
    self:_AddValidationError(string.format("%s table is missing", TableName))
    return
  end
  for ID, Row in pairs(Rows) do
    if type(Row) == "table" and IsPositiveInteger(Row.ID) then
      if self.TagByID[Row.ID] ~= nil then
        self:_AddValidationError(string.format("%s has duplicated ID %s", TableName, tostring(Row.ID)))
      else
        self.TagByID[Row.ID] = Row
      end
      if type(ID) == "number" and ID ~= Row.ID then
        self:_AddValidationError(string.format("%s row key/ID mismatch: %s/%s", TableName, tostring(ID), tostring(Row.ID)))
      end
      if not IsPositiveInteger(Row.NpcId) then
        self:_AddValidationError(string.format("%s ID %s has no NPC mapping", TableName, tostring(Row.ID)))
      end
    else
      self:_AddValidationError(string.format("%s has a row without a valid ID", TableName))
    end
  end
end

function lt_CSM_N_NewspaperData:_LoadMessagePicSlots()
  self.MessagePicSlotSet = {}
  self.MessagePicSlots = {}
  local RawSlots = self:GetClientConstValue(self.Config.MessagePicSlotsKey)
  if type(RawSlots) ~= "string" then
    self:_AddValidationError(string.format("%s key %s is missing or not a string", self.Config.Tables.ClientConst, tostring(self.Config.MessagePicSlotsKey)))
    return false
  end
  if "" == RawSlots then
    return true
  end
  local bValid = true
  for SlotValue in string.gmatch(RawSlots .. "#", "(.-)#") do
    local Slot = tonumber(SlotValue)
    if not ("" ~= SlotValue and IsPositiveInteger(Slot)) or Slot > self.Config.SlotCount then
      self:_AddValidationError(string.format("%s key %s has an invalid slot value %s", self.Config.Tables.ClientConst, tostring(self.Config.MessagePicSlotsKey), tostring(SlotValue)))
      bValid = false
    elseif self.MessagePicSlotSet[Slot] then
      self:_AddValidationError(string.format("%s key %s has a duplicated slot %s", self.Config.Tables.ClientConst, tostring(self.Config.MessagePicSlotsKey), tostring(Slot)))
      bValid = false
    else
      self.MessagePicSlotSet[Slot] = true
      self.MessagePicSlots[#self.MessagePicSlots + 1] = Slot
    end
  end
  return bValid
end

function lt_CSM_N_NewspaperData:_IndexGreenCommentTable(Rows)
  local TableName = self.Config.Tables.GreenComment
  if type(Rows) ~= "table" then
    self:_AddValidationError(string.format("%s table is missing", TableName))
    return
  end
  local SeenIDs = {}
  for _, Row in pairs(Rows) do
    if type(Row) == "table" and IsPositiveInteger(Row.ID) and IsPositiveInteger(Row.Tag) and type(Row.Level) == "number" then
      if SeenIDs[Row.ID] then
        self:_AddValidationError(string.format("%s has duplicated ID %s", TableName, tostring(Row.ID)))
      else
        SeenIDs[Row.ID] = true
      end
      local CommentLevel = _SP.DataManager.DataEnumTypeConfig.NewspaperCommentLevel
      if Row.Level ~= CommentLevel.Level1 and Row.Level ~= CommentLevel.Level3 then
        self:_AddValidationError(string.format("%s ID %s has invalid Level %s", TableName, tostring(Row.ID), tostring(Row.Level)))
      end
      local ByLevel = self.GreenCommentByTagLevel[Row.Tag]
      if nil == ByLevel then
        ByLevel = {}
        self.GreenCommentByTagLevel[Row.Tag] = ByLevel
      end
      if ByLevel[Row.Level] ~= nil then
        self:_AddValidationError(string.format("%s has duplicated Tag/Level: %s/%s", TableName, tostring(Row.Tag), tostring(Row.Level)))
      else
        ByLevel[Row.Level] = Row
      end
      if "number" ~= type(Row.Text) or Row.Text <= 0 then
        self:_AddValidationError(string.format("%s ID %s has no Text", TableName, tostring(Row.ID)))
      end
    else
      self:_AddValidationError(string.format("%s has a row with invalid ID/Tag/Level", TableName))
    end
  end
end

function lt_CSM_N_NewspaperData:_IndexFeedbackTable(Rows)
  local TableName = self.Config.Tables.PublishFeedback
  if type(Rows) ~= "table" then
    self:_AddValidationError(string.format("%s table is missing", TableName))
    return
  end
  for _, Row in pairs(Rows) do
    if type(Row) == "table" and IsPositiveInteger(Row.ID) and (Row.Tag == nil or IsNonNegativeInteger(Row.Tag)) then
      local TagID = Row.Tag
      if nil == TagID then
        TagID = self.Config.Feedback.GeneralTagID
      end
      local Pool = self.FeedbackByTag[TagID]
      if nil == Pool then
        Pool = {}
        self.FeedbackByTag[TagID] = Pool
      end
      Pool[#Pool + 1] = Row
      if nil ~= self.FeedbackByID[Row.ID] then
        self:_AddValidationError(string.format("%s has duplicated ID %s", TableName, tostring(Row.ID)))
      else
        self.FeedbackByID[Row.ID] = Row
      end
      if type(Row.Text) ~= "number" or Row.Text <= 0 then
        self:_AddValidationError(string.format("%s ID %s has no Text", TableName, tostring(Row.ID)))
      end
      if not IsPositiveInteger(Row.Weight) then
        self:_AddValidationError(string.format("%s ID %s has non-positive Weight", TableName, tostring(Row.ID)))
      end
      if TagID ~= self.Config.Feedback.GeneralTagID and nil == self.TagByID[TagID] then
        self:_AddValidationError(string.format("%s ID %s references missing Tag %s", TableName, tostring(Row.ID), tostring(TagID)))
      end
    else
      self:_AddValidationError(string.format("%s has a row with invalid ID/Tag", TableName))
    end
  end
end

function lt_CSM_N_NewspaperData:ValidateConfig()
  self.ConfigValidationErrors = _SP.DeepCopyTable(self._IndexValidationErrors or {}, {})
  local Config = self.Config
  local Tables = Config.Tables
  local SlotOrder = type(Config.SlotOrder) == "table" and Config.SlotOrder or {}
  local ImageFieldBySlot = "table" == type(Config.ImageFieldBySlot) and Config.ImageFieldBySlot or {}
  local SlotType = _SP.DataManager.DataEnumTypeConfig.NewspaperSlotType
  local CommentLevel = _SP.DataManager.DataEnumTypeConfig.NewspaperCommentLevel
  local FeedbackConfig = Config.Feedback
  local MessageCount = 0
  self:_LoadMessagePicSlots()
  local bFeedbackDrawCountsValid = IsPositiveInteger(FeedbackConfig.TagFeedbackCount) and IsPositiveInteger(FeedbackConfig.GeneralFeedbackCount) and FeedbackConfig.TagFeedbackCount + FeedbackConfig.GeneralFeedbackCount == Config.SlotCount
  if type(Config.SlotOrder) ~= "table" or #SlotOrder ~= Config.SlotCount then
    self:_AddValidationError("Newspaper slot order/count configuration is invalid")
  end
  if not IsPositiveInteger(Config.MainSlotIndex) or SlotOrder[Config.MainSlotIndex] ~= "Main" then
    self:_AddValidationError("Newspaper main slot index does not match the configured slot order")
  end
  if not IsPositiveInteger(Config.PrimaryTagIndex) then
    self:_AddValidationError("Newspaper primary TAG index is invalid")
  end
  if not bFeedbackDrawCountsValid then
    self:_AddValidationError("Newspaper feedback draw counts do not match the slot count")
  end
  for MessageID, PublicRow in pairs(self.PMessageByID) do
    if self.CMessageByID[MessageID] == nil then
      self:_AddValidationError(string.format("%s ID %s has no matching client message", Tables.PublicMessage, tostring(MessageID)))
    end
    local TaskFinish = PublicRow.TaskFinish
    local TaskStepFinish = PublicRow.TaskStepFinish
    local bHasTaskTrigger = type(TaskFinish) == "table" and #TaskFinish > 0 or type(TaskStepFinish) == "table" and #TaskStepFinish > 0
    if nil ~= TaskFinish and type(TaskFinish) ~= "table" or nil ~= TaskStepFinish and type(TaskStepFinish) ~= "table" or not bHasTaskTrigger then
      self:_AddValidationError(string.format("%s ID %s has invalid task trigger lists", Tables.PublicMessage, tostring(MessageID)))
    end
  end
  for MessageID, MessageRow in pairs(self.CMessageByID) do
    MessageCount = MessageCount + 1
    if self.PMessageByID[MessageID] == nil then
      self:_AddValidationError(string.format("%s ID %s has no matching public message", Tables.ClientMessage, tostring(MessageID)))
    end
    if type(MessageRow.Title) ~= "number" or MessageRow.Title <= 0 or "number" ~= type(MessageRow.Content) or MessageRow.Content <= 0 then
      self:_AddValidationError(string.format("%s ID %s has no title/content", Tables.ClientMessage, tostring(MessageID)))
    end
    if not IsNonNegativeInteger(MessageRow.SourceType) then
      self:_AddValidationError(string.format("%s ID %s has an invalid SourceType", Tables.ClientMessage, tostring(MessageID)))
    elseif nil == self.SourceByID[MessageRow.SourceType] then
      self:_AddValidationError(string.format("%s ID %s references missing source %s", Tables.ClientMessage, tostring(MessageID), tostring(MessageRow.SourceType)))
    end
    for _, SlotName in ipairs(SlotOrder) do
      local FieldName = ImageFieldBySlot[SlotName]
      if type(FieldName) == "string" and "" ~= FieldName then
        local ImagePath = MessageRow[FieldName]
        if type(ImagePath) ~= "string" or "" == ImagePath then
          self:_AddValidationError(string.format("%s ID %s has no image in %s", Tables.ClientMessage, tostring(MessageID), FieldName))
        end
      end
    end
    if "table" ~= type(MessageRow.Tags) or 0 == #MessageRow.Tags then
      self:_AddValidationError(string.format("%s ID %s has no ordered TAG list", Tables.ClientMessage, tostring(MessageID)))
    else
      for _, TagID in ipairs(MessageRow.Tags) do
        if not IsPositiveInteger(TagID) or nil == self.TagByID[TagID] then
          self:_AddValidationError(string.format("%s ID %s has invalid TAG %s", Tables.ClientMessage, tostring(MessageID), tostring(TagID)))
        end
      end
    end
  end
  if 0 == MessageCount then
    self:_AddValidationError(string.format("%s has no rows", Tables.ClientMessage))
  end
  for TagID, _ in pairs(self.TagByID) do
    local TagRow = self.TagByID[TagID]
    if "string" ~= type(TagRow.IconPath) or "" == TagRow.IconPath then
      self:_AddValidationError(string.format("%s ID %s has no icon path", Tables.Tag, tostring(TagID)))
    end
    if #self.MessagePicSlots > 0 and ("string" ~= type(TagRow.MessagePicPath) or "" == TagRow.MessagePicPath) then
      self:_AddValidationError(string.format("%s ID %s has no newspaper message picture path", Tables.Tag, tostring(TagID)))
    end
    local ByLevel = self.GreenCommentByTagLevel[TagID] or {}
    if nil == ByLevel[CommentLevel.Level1] then
      self:_AddValidationError(string.format("%s is missing Level1 for Tag %s", Tables.GreenComment, tostring(TagID)))
    end
    if nil == ByLevel[CommentLevel.Level3] then
      self:_AddValidationError(string.format("%s is missing Level3 for Tag %s", Tables.GreenComment, tostring(TagID)))
    end
    local Pool = self.FeedbackByTag[TagID] or {}
    if bFeedbackDrawCountsValid and self:_CountUniqueFeedbackTexts(Pool) < FeedbackConfig.TagFeedbackCount then
      self:_AddValidationError(string.format("%s needs at least %d distinct texts for Tag %s", Tables.PublishFeedback, FeedbackConfig.TagFeedbackCount, tostring(TagID)))
    end
  end
  local GeneralPool = self.FeedbackByTag[FeedbackConfig.GeneralTagID] or {}
  if bFeedbackDrawCountsValid and self:_CountUniqueFeedbackTexts(GeneralPool) < FeedbackConfig.GeneralFeedbackCount then
    self:_AddValidationError(string.format("%s needs at least %d distinct general texts", Tables.PublishFeedback, FeedbackConfig.GeneralFeedbackCount))
  end
  for Index, SlotName in ipairs(SlotOrder) do
    if SlotType[SlotName] ~= Index then
      self:_AddValidationError(string.format("NewspaperSlotType does not match configured slot order at %s", SlotName))
    end
    if type(ImageFieldBySlot[SlotName]) ~= "string" or "" == ImageFieldBySlot[SlotName] then
      self:_AddValidationError(string.format("Newspaper image field is missing for slot %s", SlotName))
    end
  end
  if #self.ConfigValidationErrors > 0 then
    _SP.Logger.LogWarn("[Newspaper] Config validation found %d error(s): %s", #self.ConfigValidationErrors, table.concat(self.ConfigValidationErrors, "; "))
  end
  return 0 == #self.ConfigValidationErrors
end

function lt_CSM_N_NewspaperData:_CountUniqueFeedbackTexts(Pool)
  local TextSet = {}
  local Count = 0
  for _, Row in ipairs(Pool) do
    if type(Row.Text) == "number" and Row.Text > 0 and not TextSet[Row.Text] then
      TextSet[Row.Text] = true
      Count = Count + 1
    end
  end
  return Count
end

function lt_CSM_N_NewspaperData:IsConfigValid()
  return 0 == #self.ConfigValidationErrors
end

function lt_CSM_N_NewspaperData:GetConfigValidationErrors()
  return _SP.DeepCopyTable(self.ConfigValidationErrors, {})
end

function lt_CSM_N_NewspaperData:GetPublicMessageConfig(MessageID)
  return self.PMessageByID[MessageID]
end

function lt_CSM_N_NewspaperData:GetMessageConfig(MessageID)
  return self.CMessageByID[MessageID]
end

function lt_CSM_N_NewspaperData:_BuildSourceDesc(MessageID)
  local PublicRow = self.PMessageByID[MessageID]
  if nil == PublicRow then
    return ""
  end
  local TaskFinish = PublicRow.TaskFinish
  local TaskStepFinish = PublicRow.TaskStepFinish
  local TaskLink = type(TaskFinish) == "table" and IsPositiveInteger(TaskFinish[1]) and IsPositiveInteger(TaskFinish[2]) and TaskFinish or TaskStepFinish
  if not (type(TaskLink) == "table" and IsPositiveInteger(TaskLink[1])) or not IsPositiveInteger(TaskLink[2]) then
    return ""
  end
  local DataManager = _SP.DataManager
  local TableType = DataManager.DBConfig.TableType
  if nil == TableType.C_TaskConfigReadTarget then
    return ""
  end
  local ReadTarget = DataManager:GetTableRowByID(TableType.C_TaskConfigReadTarget, TaskLink[1])
  local TaskUIType = nil ~= ReadTarget and TableType[ReadTarget.TaskUISheet] or nil
  local TaskUIRow = nil ~= TaskUIType and DataManager:GetTableRowByID(TaskUIType, TaskLink[2]) or nil
  if nil == TaskUIRow or not IsPositiveInteger(TaskUIRow.task_name) then
    return ""
  end
  local TaskName = _SP.MultiLanguageManager:GetLanguageTransData(TaskUIRow.task_name)
  local Format = _SP.MultiLanguageManager:GetLanguageTransData(self.Config.SourceDescFormatID)
  if type(TaskName) ~= "string" or "" == TaskName or type(Format) ~= "string" or "" == Format then
    return ""
  end
  return _SP.LocalizeUtil.FormatText(Format, TaskName) or ""
end

function lt_CSM_N_NewspaperData:BuildMessageConfig(MessageID)
  local MessageRow = self.CMessageByID[MessageID]
  if nil == MessageRow then
    return nil
  end
  local Config = _SP.DeepCopyTable(MessageRow, {})
  Config.SourceDesc = self:_BuildSourceDesc(MessageID)
  return Config
end

function lt_CSM_N_NewspaperData:BuildMessageDisplayData(MessageID, Slot)
  local MessageRow = self.CMessageByID[MessageID]
  if nil == MessageRow then
    return nil
  end
  if nil ~= Slot and (not IsPositiveInteger(Slot) or Slot > self.Config.SlotCount) then
    return nil
  end
  local SourceRow = self.SourceByID[MessageRow.SourceType]
  return {
    ID = MessageID,
    Config = self:BuildMessageConfig(MessageID),
    SourceConfig = nil ~= SourceRow and _SP.DeepCopyTable(SourceRow, {}) or false,
    TagMessagePicPath = nil ~= Slot and self:GetTagMessagePicPath(MessageID, Slot) or ""
  }
end

function lt_CSM_N_NewspaperData:GetMessagePicSlots()
  return _SP.DeepCopyTable(self.MessagePicSlots, {})
end

function lt_CSM_N_NewspaperData:GetTagMessagePicPath(MessageID, Slot)
  if not self.MessagePicSlotSet[Slot] then
    return ""
  end
  local MessageRow = self.CMessageByID[MessageID]
  if nil == MessageRow or type(MessageRow.Tags) ~= "table" then
    return ""
  end
  local TagID = MessageRow.Tags[self.Config.PrimaryTagIndex]
  local TagRow = self.TagByID[TagID]
  if nil == TagRow or type(TagRow.MessagePicPath) ~= "string" then
    return ""
  end
  return TagRow.MessagePicPath
end

function lt_CSM_N_NewspaperData:GetTagConfig(TagID)
  return self.TagByID[TagID]
end

function lt_CSM_N_NewspaperData:GetGreenCommentConfig(TagID, Level)
  local ByLevel = self.GreenCommentByTagLevel[TagID]
  return nil ~= ByLevel and ByLevel[Level] or nil
end

function lt_CSM_N_NewspaperData:GetFeedbackPool(TagID)
  return self.FeedbackByTag[TagID] or {}
end

function lt_CSM_N_NewspaperData:GetFeedbackConfig(FeedbackID)
  return self.FeedbackByID[FeedbackID]
end

function lt_CSM_N_NewspaperData:GetClientConstValue(Key)
  local Row = self.CConstByKey[Key]
  return nil ~= Row and Row.Value or nil
end

function lt_CSM_N_NewspaperData:GetPublicConstValue(Key)
  local Row = self.PConstByKey[Key]
  return nil ~= Row and Row.Value or nil
end

function lt_CSM_N_NewspaperData:GetOrderedMessageTags(MessageID)
  local Row = self.CMessageByID[MessageID]
  if nil == Row or type(Row.Tags) ~= "table" then
    return {}
  end
  return _SP.DeepCopyTable(Row.Tags, {})
end

function lt_CSM_N_NewspaperData:BuildIssueView(Issue)
  local Config = self.Config
  local InvalidID = Config.InvalidID
  local bIssueIsTable = type(Issue) == "table"
  if not bIssueIsTable then
    Issue = {}
  end
  local bMessageIDsAreTable = IsDenseArray(Issue.message_ids)
  local bFeedbackIDsAreTable = IsDenseArray(Issue.feedback_config_ids)
  local MessageIDs = bMessageIDsAreTable and Issue.message_ids or {}
  local FeedbackIDs = bFeedbackIDsAreTable and Issue.feedback_config_ids or {}
  local bPeriodIDValid = IsNonNegativeInteger(Issue.period_id)
  local PeriodID = bPeriodIDValid and Issue.period_id or InvalidID
  local View = {
    PeriodID = PeriodID,
    MessageIDs = {},
    FeedbackConfigIDs = {},
    MessageConfigs = {},
    MessageSourceConfigs = {},
    TagMessagePicPaths = {},
    FeedbackConfigs = {},
    MainTagID = InvalidID,
    NpcID = InvalidID,
    bValid = bIssueIsTable and bPeriodIDValid,
    MissingMessageIDs = {},
    MissingFeedbackConfigIDs = {}
  }
  if not (bMessageIDsAreTable and #MessageIDs == Config.SlotCount and bFeedbackIDsAreTable) or #FeedbackIDs ~= Config.SlotCount then
    View.bValid = false
  end
  for Index = 1, Config.SlotCount do
    local MessageID = IsPositiveInteger(MessageIDs[Index]) and MessageIDs[Index] or InvalidID
    View.MessageIDs[Index] = MessageID
    local MessageRow = self.CMessageByID[MessageID]
    if nil == MessageRow then
      View.MessageConfigs[Index] = false
      View.MessageSourceConfigs[Index] = false
      View.TagMessagePicPaths[Index] = ""
      View.MissingMessageIDs[#View.MissingMessageIDs + 1] = MessageID
      View.bValid = false
    else
      View.MessageConfigs[Index] = self:BuildMessageConfig(MessageID)
      local SourceRow = self.SourceByID[MessageRow.SourceType]
      if nil == SourceRow then
        View.MessageSourceConfigs[Index] = false
        View.bValid = false
      else
        View.MessageSourceConfigs[Index] = _SP.DeepCopyTable(SourceRow, {})
      end
      View.TagMessagePicPaths[Index] = self:GetTagMessagePicPath(MessageID, Index)
      if self.MessagePicSlotSet[Index] and View.TagMessagePicPaths[Index] == "" then
        View.bValid = false
      end
      if Index == Config.MainSlotIndex then
        if "table" == type(MessageRow.Tags) then
          View.MainTagID = MessageRow.Tags[Config.PrimaryTagIndex] or InvalidID
        end
        local TagRow = self.TagByID[View.MainTagID]
        if nil ~= TagRow and IsPositiveInteger(TagRow.NpcId) then
          View.NpcID = TagRow.NpcId
        else
          View.bValid = false
          View.NpcID = InvalidID
        end
      end
    end
    local FeedbackID = IsPositiveInteger(FeedbackIDs[Index]) and FeedbackIDs[Index] or InvalidID
    View.FeedbackConfigIDs[Index] = FeedbackID
    local FeedbackRow = self.FeedbackByID[FeedbackID]
    if nil == FeedbackRow then
      View.FeedbackConfigs[Index] = false
      View.MissingFeedbackConfigIDs[#View.MissingFeedbackConfigIDs + 1] = FeedbackID
      View.bValid = false
    else
      View.FeedbackConfigs[Index] = _SP.DeepCopyTable(FeedbackRow, {})
    end
  end
  return View
end

return lt_CSM_N_NewspaperData
