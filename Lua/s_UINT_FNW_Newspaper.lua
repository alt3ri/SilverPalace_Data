local s_UINT_FNW_Newspaper = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local NewspaperConfigClass = _SP.MakeClass("Module/CommonSubModule/SubModule_Newspaper/SMC_Common_Newspaper")
local NewspaperConfig = NewspaperConfigClass.New().NewspaperConfig
local FAKE_ALREADY_PUBLISHED_RESULT = -9901
local FAKE_INITIAL_MESSAGE_RATIO = 0

function s_UINT_FNW_Newspaper:OnConstruct()
  self.NewspaperResponseDelaySeconds = 0.2
  self._PendingTimerList = {}
  self._CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self._NewspaperConfig = NewspaperConfig
  self._PeriodID = 1
  self._AvailableMessageIDs = {}
  self._AvailableMessageSet = {}
  self._PendingMessageIDs = {}
  self._History = {}
  self._PublishedIssue = nil
  self:_LoadConfiguredMessageIDs()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_NEWSPAPER_ALL_RSP.cmd, self, self.FakeResponse_All)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_NEWSPAPER_PUBLISH_RSP.cmd, self, self.FakeResponse_Publish)
end

function s_UINT_FNW_Newspaper:OnInitialize()
end

function s_UINT_FNW_Newspaper:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_NEWSPAPER_ALL_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_NEWSPAPER_PUBLISH_RSP.cmd)
  if self._CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._CoreTickHandle)
    self._CoreTickHandle = nil
  end
  if nil ~= self._PendingTimerList then
    for _, TimerEntry in ipairs(self._PendingTimerList) do
      TimerEntry.Timer:Reset()
      TimerEntry.Timer:UnBind()
    end
    self._PendingTimerList = {}
  end
  self._AvailableMessageIDs = {}
  self._AvailableMessageSet = {}
  self._PendingMessageIDs = {}
  self._History = {}
  self._PublishedIssue = nil
end

function s_UINT_FNW_Newspaper:OnCoreTick(DeltaTime)
  if self._PendingTimerList == nil then
    return
  end
  for Index = #self._PendingTimerList, 1, -1 do
    local TimerEntry = self._PendingTimerList[Index]
    if TimerEntry.Timer:TickEvent(DeltaTime) then
      TimerEntry.Timer:UnBind()
      table.remove(self._PendingTimerList, Index)
    end
  end
end

function s_UINT_FNW_Newspaper:_CallResponse(LuaObject, Callback, Response, SystemHandlerName, bAllowCallback)
  local DelaySeconds = self.NewspaperResponseDelaySeconds or 0
  if DelaySeconds <= 0 then
    self:_DispatchResponse(LuaObject, Callback, Response, SystemHandlerName, bAllowCallback)
    return
  end
  self:_ScheduleResponse(DelaySeconds, LuaObject, Callback, Response, SystemHandlerName, bAllowCallback)
end

function s_UINT_FNW_Newspaper:_ScheduleResponse(DelaySeconds, LuaObject, Callback, Response, SystemHandlerName, bAllowCallback)
  local TimerEntry = {
    Timer = _SP.DeclarationUtil.LuaTimerEvent(),
    LuaObject = LuaObject,
    Callback = Callback,
    Response = Response,
    SystemHandlerName = SystemHandlerName,
    bAllowCallback = true == bAllowCallback
  }
  TimerEntry.Timer:Bind(self, self._OnResponseTimer, TimerEntry)
  TimerEntry.Timer:Start(false, DelaySeconds)
  self._PendingTimerList[#self._PendingTimerList + 1] = TimerEntry
end

function s_UINT_FNW_Newspaper:_OnResponseTimer(TimerEntry)
  self:_DispatchResponse(TimerEntry.LuaObject, TimerEntry.Callback, TimerEntry.Response, TimerEntry.SystemHandlerName, TimerEntry.bAllowCallback)
end

function s_UINT_FNW_Newspaper:_DispatchResponse(LuaObject, Callback, Response, SystemHandlerName, bAllowCallback)
  local NewspaperSystem = self:_GetNewspaperSystem()
  if nil ~= NewspaperSystem and type(SystemHandlerName) == "string" then
    local Handler = NewspaperSystem[SystemHandlerName]
    if type(Handler) == "function" then
      Handler(NewspaperSystem, Response)
      return
    end
  end
  if true == bAllowCallback and type(Callback) == "function" then
    self.ParentSubModule:Call(LuaObject, Callback, Response)
  end
end

function s_UINT_FNW_Newspaper:FakeResponse_All(LuaObject, Callback)
  local Response = {
    result = 0,
    period_id = self._PeriodID,
    available_message_ids = _SP.DeepCopyTable(self._AvailableMessageIDs, {}),
    news_history = _SP.DeepCopyTable(self._History, {})
  }
  self:_CallResponse(LuaObject, Callback, Response, "OnAllDataRsp", true)
end

function s_UINT_FNW_Newspaper:FakeResponse_Publish(LuaObject, Callback, Body)
  local NewspaperSystem = self:_GetNewspaperSystem()
  if nil == NewspaperSystem then
    return
  end
  if nil ~= self._PublishedIssue then
    self:_CallResponse(LuaObject, Callback, {result = FAKE_ALREADY_PUBLISHED_RESULT}, "OnPublishRsp")
    return
  end
  local MessageIDs = type(Body) == "table" and Body.message_ids or nil
  local FeedbackIDs = type(Body) == "table" and Body.feedback_config_ids or nil
  local SlotCount = self._NewspaperConfig.SlotCount
  if type(MessageIDs) ~= "table" or #MessageIDs ~= SlotCount or type(FeedbackIDs) ~= "table" or #FeedbackIDs ~= SlotCount then
    self:_CallResponse(LuaObject, Callback, {result = -9902}, "OnPublishRsp")
    return
  end
  local SeenIDs = {}
  for _, MessageID in ipairs(MessageIDs) do
    if not self._AvailableMessageSet[MessageID] or SeenIDs[MessageID] then
      self:_CallResponse(LuaObject, Callback, {result = -9903}, "OnPublishRsp")
      return
    end
    SeenIDs[MessageID] = true
  end
  local Issue = {
    period_id = self._PeriodID,
    message_ids = _SP.DeepCopyTable(MessageIDs, {}),
    feedback_config_ids = _SP.DeepCopyTable(FeedbackIDs, {})
  }
  self._PublishedIssue = Issue
  self._History = {
    _SP.DeepCopyTable(Issue, {})
  }
  self:_RemovePublishedMessages(MessageIDs)
  self:_CallResponse(LuaObject, Callback, {
    result = 0,
    issue = _SP.DeepCopyTable(Issue, {})
  }, "OnPublishRsp")
end

function s_UINT_FNW_Newspaper:_LoadConfiguredMessageIDs()
  local TableType = _SP.DataManager.DBConfig.TableType[self._NewspaperConfig.Tables.PublicMessage]
  local Rows = _SP.DataManager:GetTable(TableType) or {}
  local AllIDs = {}
  local Seen = {}
  for MessageID, Row in pairs(Rows) do
    local ID = type(Row) == "table" and Row.ID or MessageID
    if type(ID) == "number" and ID > 0 and 0 == ID % 1 and not Seen[ID] then
      Seen[ID] = true
      AllIDs[#AllIDs + 1] = ID
    end
  end
  table.sort(AllIDs)
  local Ratio = FAKE_INITIAL_MESSAGE_RATIO
  if Ratio < 0 then
    Ratio = 0
  elseif Ratio > 1 then
    Ratio = 1
  end
  local InjectCount = math.floor(#AllIDs * Ratio)
  self._PendingMessageIDs = {}
  for Index, ID in ipairs(AllIDs) do
    if Index <= InjectCount then
      self._AvailableMessageSet[ID] = true
      self._AvailableMessageIDs[#self._AvailableMessageIDs + 1] = ID
    else
      self._PendingMessageIDs[#self._PendingMessageIDs + 1] = ID
    end
  end
end

function s_UINT_FNW_Newspaper:_RemovePublishedMessages(MessageIDs)
  local RemoveSet = {}
  for _, MessageID in ipairs(MessageIDs) do
    RemoveSet[MessageID] = true
    self._AvailableMessageSet[MessageID] = nil
  end
  local RemainingIDs = {}
  for _, MessageID in ipairs(self._AvailableMessageIDs) do
    if not RemoveSet[MessageID] then
      RemainingIDs[#RemainingIDs + 1] = MessageID
    end
  end
  self._AvailableMessageIDs = RemainingIDs
end

function s_UINT_FNW_Newspaper:_GetNewspaperSystem()
  local NewspaperSubModule = _SP.ModuleManager:GetSubModule("Newspaper")
  if nil == NewspaperSubModule then
    return nil
  end
  return NewspaperSubModule:GetSubModuleSystem("Newspaper")
end

function s_UINT_FNW_Newspaper:InjectMessageAdd(MessageID)
  if type(MessageID) ~= "number" or MessageID <= 0 then
    return false
  end
  if not self._AvailableMessageSet[MessageID] then
    self._AvailableMessageSet[MessageID] = true
    self._AvailableMessageIDs[#self._AvailableMessageIDs + 1] = MessageID
    self:_RemovePendingMessage(MessageID)
  end
  local NewspaperSystem = self:_GetNewspaperSystem()
  if nil == NewspaperSystem then
    return false
  end
  NewspaperSystem:OnMessageAddNtf({message_id = MessageID})
  return true
end

function s_UINT_FNW_Newspaper:AddRandomMessage()
  local Pending = self._PendingMessageIDs
  if type(Pending) ~= "table" or 0 == #Pending then
    _SP.Logger.LogWarn("[Newspaper][FakeNet] no pending message left to add")
    return false
  end
  local MessageID = Pending[math.random(1, #Pending)]
  local bOk = self:InjectMessageAdd(MessageID)
  _SP.Logger.LogFormat("[Newspaper][FakeNet] random add message ID=%s ok=%s pending=%d", tostring(MessageID), tostring(bOk), #self._PendingMessageIDs)
  return bOk
end

function s_UINT_FNW_Newspaper:_RemovePendingMessage(MessageID)
  local Pending = self._PendingMessageIDs
  if type(Pending) ~= "table" then
    return
  end
  for Index, ID in ipairs(Pending) do
    if ID == MessageID then
      table.remove(Pending, Index)
      return
    end
  end
end

function s_UINT_FNW_Newspaper:RunLogicTests()
  local NewspaperSystem = self:_GetNewspaperSystem()
  if nil == NewspaperSystem then
    return false, {
      {
        Name = "system_available",
        Passed = false
      }
    }
  end
  local Data = NewspaperSystem._Data
  local Config = self._NewspaperConfig
  local CommentLevel = _SP.DataManager.DataEnumTypeConfig.NewspaperCommentLevel
  local SavedData = {
    PMessageByID = Data.PMessageByID,
    CMessageByID = Data.CMessageByID,
    SourceByID = Data.SourceByID,
    TagByID = Data.TagByID,
    MessagePicSlotSet = Data.MessagePicSlotSet,
    GreenCommentByTagLevel = Data.GreenCommentByTagLevel,
    FeedbackByTag = Data.FeedbackByTag,
    FeedbackByID = Data.FeedbackByID,
    ConfigValidationErrors = Data.ConfigValidationErrors,
    IndexValidationErrors = Data._IndexValidationErrors
  }
  local SavedSystem = {
    PeriodID = NewspaperSystem._PeriodID,
    PeriodStartTimestamp = NewspaperSystem._PeriodStartTimestamp,
    PeriodDurationSeconds = NewspaperSystem._PeriodDurationSeconds,
    PeriodConfigLoaded = NewspaperSystem._bPeriodConfigLoaded,
    PeriodConfigValid = NewspaperSystem._bPeriodConfigValid,
    NextPeriodSyncTimestamp = NewspaperSystem._NextPeriodSyncTimestamp,
    ExpiredNPCFlowCleared = NewspaperSystem._bExpiredNPCFlowCleared,
    NPCFlowNeedsTimeSync = NewspaperSystem._bNPCFlowNeedsTimeSync,
    NextNPCFlowRetryTimestamp = NewspaperSystem._NextNPCFlowRetryTimestamp,
    LastNPCFlowSyncInfo = NewspaperSystem._LastNPCFlowSyncInfo,
    AvailableMessageIDs = NewspaperSystem._AvailableMessageIDs,
    AvailableMessageSet = NewspaperSystem._AvailableMessageSet,
    History = NewspaperSystem._History,
    Slots = NewspaperSystem._Slots,
    CompositionActive = NewspaperSystem._bCompositionActive,
    FullRequestPending = NewspaperSystem._bFullDataRequestPending,
    PublishPending = NewspaperSystem._bPublishPending,
    PendingPayload = NewspaperSystem._PendingPublishPayload,
    InitialDataWaitingHandle = NewspaperSystem._InitialDataWaitingHandle,
    MessageDelegate = NewspaperSystem.OnMessageDataUpdatedDelegate,
    PeriodDelegate = NewspaperSystem.OnPeriodChangedDelegate,
    CompositionDelegate = NewspaperSystem.OnCompositionChangedDelegate,
    CommentDelegate = NewspaperSystem.OnCommentResultDelegate,
    PublishDelegate = NewspaperSystem.OnPublishResultDelegate,
    RequestAllData = rawget(NewspaperSystem, "RequestAllData"),
    GetOtherSubModule = rawget(NewspaperSystem, "GetOtherSubModule"),
    IsCachedPeriodExpired = rawget(NewspaperSystem, "_IsCachedPeriodExpired")
  }
  local OriginalRandom = math.random
  local Results = {}
  local bAllPassed = true
  Data.CMessageByID = {
    [1001] = {
      ID = 1001,
      Tags = {2, 2},
      SourceType = 1
    },
    [1002] = {
      ID = 1002,
      Tags = {1},
      SourceType = 1
    },
    [1003] = {
      ID = 1003,
      Tags = {2},
      SourceType = 1
    },
    [1004] = {
      ID = 1004,
      Tags = {2, 1},
      SourceType = 1
    }
  }
  Data.PMessageByID = {
    [1001] = {
      ID = 1001,
      TaskFinish = {1, 31001}
    }
  }
  Data.SourceByID = {
    [1] = {
      ID = 1,
      MessageBgPath = "/Test/Envelope"
    }
  }
  Data.TagByID = {
    [1] = {
      ID = 1,
      NpcId = 501,
      IconPath = "/Test/Tag1",
      MessagePicPath = "/Test/Pic1"
    },
    [2] = {
      ID = 2,
      NpcId = 502,
      IconPath = "/Test/Tag2",
      MessagePicPath = "/Test/Pic2"
    }
  }
  Data.MessagePicSlotSet = {
    [1] = true,
    [2] = true
  }
  Data.GreenCommentByTagLevel = {
    [1] = {
      [CommentLevel.Level1] = {
        ID = 2001,
        Tag = 1,
        Level = CommentLevel.Level1,
        Text = 2101
      },
      [CommentLevel.Level3] = {
        ID = 2002,
        Tag = 1,
        Level = CommentLevel.Level3,
        Text = 2102
      }
    },
    [2] = {
      [CommentLevel.Level1] = {
        ID = 2003,
        Tag = 2,
        Level = CommentLevel.Level1,
        Text = 2103
      },
      [CommentLevel.Level3] = {
        ID = 2004,
        Tag = 2,
        Level = CommentLevel.Level3,
        Text = 2104
      }
    }
  }
  Data.FeedbackByTag = {}
  Data.FeedbackByID = {}
  Data.ConfigValidationErrors = {}
  Data:_IndexFeedbackTable({
    {
      ID = 3001,
      Text = 4001,
      Weight = 1
    },
    {
      ID = 3002,
      Text = 4002,
      Weight = 2
    },
    {
      ID = 3003,
      Tag = Config.Feedback.GeneralTagID,
      Text = 4002,
      Weight = 5
    },
    {
      ID = 3011,
      Tag = 1,
      Text = 4101,
      Weight = 1
    },
    {
      ID = 3012,
      Tag = 1,
      Text = 4102,
      Weight = 3
    },
    {
      ID = 3021,
      Tag = 2,
      Text = 4201,
      Weight = 1
    },
    {
      ID = 3022,
      Tag = 2,
      Text = 4202,
      Weight = 3
    }
  })
  local GeneralPool = Data:GetFeedbackPool(Config.Feedback.GeneralTagID)
  local GeneralIDs = {}
  for _, Row in ipairs(GeneralPool) do
    GeneralIDs[Row.ID] = true
  end
  bAllPassed = self:_RecordLogicTest(Results, "blank_feedback_tag_joins_general_pool", 0 == #Data.ConfigValidationErrors and 3 == #GeneralPool and GeneralIDs[3001] and GeneralIDs[3002] and GeneralIDs[3003]) and bAllPassed
  Data._IndexValidationErrors = {}
  NewspaperSystem._PeriodID = 9
  NewspaperSystem._AvailableMessageIDs = {
    1001,
    1002,
    1003,
    1004
  }
  NewspaperSystem._AvailableMessageSet = {
    [1001] = true,
    [1002] = true,
    [1003] = true,
    [1004] = true
  }
  NewspaperSystem._History = {}
  NewspaperSystem._Slots = {}
  for Slot = 1, Config.SlotCount do
    NewspaperSystem._Slots[Slot] = Config.EmptyMessageID
  end
  NewspaperSystem._bCompositionActive = false
  NewspaperSystem._bFullDataRequestPending = false
  NewspaperSystem._bPublishPending = false
  NewspaperSystem._PendingPublishPayload = nil
  NewspaperSystem._InitialDataWaitingHandle = nil
  NewspaperSystem.OnMessageDataUpdatedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  NewspaperSystem.OnPeriodChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  NewspaperSystem.OnCompositionChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  NewspaperSystem.OnCommentResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  NewspaperSystem.OnPublishResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local MessageConfig = NewspaperSystem:GetMessageConfig(1001)
  local MessageDisplay = NewspaperSystem:GetMessageDisplayData(1001)
  local AvailableMessages = NewspaperSystem:GetAvailableMessages()
  local TaskUI = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, 31001)
  local ExpectedSourceDesc = nil ~= TaskUI and _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(Config.SourceDescFormatID), _SP.MultiLanguageManager:GetLanguageTransData(TaskUI.task_name)) or ""
  bAllPassed = self:_RecordLogicTest(Results, "task_source_description_in_message_config", nil ~= MessageConfig and MessageConfig.SourceDesc == ExpectedSourceDesc and "" ~= ExpectedSourceDesc and nil ~= MessageDisplay and MessageDisplay.Config.SourceDesc == ExpectedSourceDesc and #AvailableMessages == Config.SlotCount and AvailableMessages[1].Config.SourceDesc == ExpectedSourceDesc and "" == AvailableMessages[2].Config.SourceDesc and nil == Data.CMessageByID[1001].SourceDesc) and bAllPassed
  NewspaperSystem:BeginComposition()
  NewspaperSystem:PlaceMessage(1, 1001)
  NewspaperSystem:PlaceMessage(2, 1002)
  local bPlacedThird, DuplicateTagComment = NewspaperSystem:PlaceMessage(3, 1003)
  bAllPassed = self:_RecordLogicTest(Results, "duplicate_tag_counts_once", bPlacedThird and nil ~= DuplicateTagComment and 2 == DuplicateTagComment.Tag and DuplicateTagComment.Level == CommentLevel.Level1) and bAllPassed
  local bDuplicateRejected, DuplicateError = NewspaperSystem:PlaceMessage(4, 1003)
  bAllPassed = self:_RecordLogicTest(Results, "duplicate_message_rejected", not bDuplicateRejected and "duplicate_message" == DuplicateError) and bAllPassed
  local bReplaced, ReplacementComment = NewspaperSystem:ReplaceMessage(1, 1004)
  bAllPassed = self:_RecordLogicTest(Results, "replacement_recounts_tags", bReplaced and nil ~= ReplacementComment and 2 == ReplacementComment.Tag and ReplacementComment.Level == CommentLevel.Level1) and bAllPassed
  NewspaperSystem:SwapMessageSlots(1, 2)
  local SlotsAfterSwap = NewspaperSystem:GetSlotComposition()
  bAllPassed = self:_RecordLogicTest(Results, "fixed_slot_swap", 1002 == SlotsAfterSwap[1] and 1004 == SlotsAfterSwap[2]) and bAllPassed
  NewspaperSystem:EndComposition()
  Data.CMessageByID[1001].Tags = {1, 2}
  Data.CMessageByID[1002].Tags = {2, 1}
  Data.CMessageByID[1003].Tags = {2, 1}
  NewspaperSystem:BeginComposition()
  NewspaperSystem:PlaceMessage(1, 1001)
  NewspaperSystem:PlaceMessage(2, 1002)
  local bPlacedOrderTarget, OrderedComment = NewspaperSystem:PlaceMessage(3, 1003)
  bAllPassed = self:_RecordLogicTest(Results, "configured_tag_order_wins", bPlacedOrderTarget and nil ~= OrderedComment and 2 == OrderedComment.Tag and OrderedComment.Level == CommentLevel.Level3) and bAllPassed
  NewspaperSystem:EndComposition()
  local WeightedPool = {
    {
      ID = 6001,
      Tag = 1,
      Text = 6101,
      Weight = 1
    },
    {
      ID = 6002,
      Tag = 1,
      Text = 6102,
      Weight = 3
    }
  }
  math.random = s_UINT_FNW_Newspaper.RandomFirst
  local FirstWeightedRow = NewspaperSystem:_DrawWeightedFeedback(WeightedPool, {})
  math.random = s_UINT_FNW_Newspaper.RandomLast
  local LastWeightedRow = NewspaperSystem:_DrawWeightedFeedback(WeightedPool, {})
  math.random = OriginalRandom
  bAllPassed = self:_RecordLogicTest(Results, "feedback_weight_boundaries", nil ~= FirstWeightedRow and FirstWeightedRow.ID == 6001 and nil ~= LastWeightedRow and LastWeightedRow.ID == 6002) and bAllPassed
  NewspaperSystem:BeginComposition()
  NewspaperSystem:PlaceMessage(1, 1001)
  NewspaperSystem:PlaceMessage(2, 1002)
  NewspaperSystem:PlaceMessage(3, 1003)
  NewspaperSystem:PlaceMessage(4, 1004)
  local FeedbackIDs = NewspaperSystem:_DrawPublicationFeedbackIDs()
  local UniqueTexts = {}
  local UniqueTextCount = 0
  local GeneralFeedbackCount = 0
  if type(FeedbackIDs) == "table" then
    for _, FeedbackID in ipairs(FeedbackIDs) do
      local FeedbackRow = Data:GetFeedbackConfig(FeedbackID)
      if nil ~= FeedbackRow and not UniqueTexts[FeedbackRow.Text] then
        UniqueTexts[FeedbackRow.Text] = true
        UniqueTextCount = UniqueTextCount + 1
      end
      if nil ~= FeedbackRow and (nil == FeedbackRow.Tag or FeedbackRow.Tag == Config.Feedback.GeneralTagID) then
        GeneralFeedbackCount = GeneralFeedbackCount + 1
      end
    end
  end
  bAllPassed = self:_RecordLogicTest(Results, "feedback_draws_four_distinct_texts", type(FeedbackIDs) == "table" and #FeedbackIDs == Config.SlotCount and UniqueTextCount == Config.SlotCount and GeneralFeedbackCount == Config.Feedback.GeneralFeedbackCount) and bAllPassed
  local IssueView = Data:BuildIssueView({
    period_id = 9,
    message_ids = {
      1001,
      1002,
      1003,
      1004
    },
    feedback_config_ids = FeedbackIDs or {}
  })
  bAllPassed = self:_RecordLogicTest(Results, "id_history_reconstruction", IssueView.bValid and 9 == IssueView.PeriodID and 1001 == IssueView.MessageIDs[1] and 1 == IssueView.MainTagID and 501 == IssueView.NpcID and IssueView.MessageConfigs[1].SourceDesc == ExpectedSourceDesc) and bAllPassed
  NewspaperSystem._PeriodID = 12
  NewspaperSystem._History = {
    {
      period_id = 9,
      message_ids = {
        1001,
        1002,
        1003,
        1004
      },
      feedback_config_ids = {
        1,
        2,
        3,
        4
      }
    },
    {
      period_id = 13,
      message_ids = {
        1001,
        1002,
        1003,
        1004
      },
      feedback_config_ids = {
        1,
        2,
        3,
        4
      }
    },
    {
      period_id = 11,
      message_ids = {
        1002,
        1001,
        1003,
        1004
      },
      feedback_config_ids = {
        1,
        2,
        3,
        4
      }
    }
  }
  local UnpublishedNPCID = NewspaperSystem:_GetCurrentPeriodPublishedNPCID()
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_ignores_issues_outside_current_period", nil == UnpublishedNPCID) and bAllPassed
  NewspaperSystem._FakeInstanceSystemModule = {
    CallCount = 0,
    UpdateExternalFilterInfo = s_UINT_FNW_Newspaper.TestUpdateExternalFilterInfo
  }
  NewspaperSystem.GetOtherSubModule = s_UINT_FNW_Newspaper.TestGetOtherSubModule
  NewspaperSystem:_SyncNPCFlowFilter()
  local FakeInstanceSystemModule = NewspaperSystem._FakeInstanceSystemModule
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_clears_filter_when_current_issue_unpublished", FakeInstanceSystemModule.FilterType == UE.ESPLEExternalFilterType.Newspaper and "table" == type(FakeInstanceSystemModule.IDs) and 0 == #FakeInstanceSystemModule.IDs) and bAllPassed
  NewspaperSystem._History[#NewspaperSystem._History + 1] = {
    period_id = 12,
    message_ids = {
      1002,
      1001,
      1003,
      1004
    },
    feedback_config_ids = {
      1,
      2,
      3,
      4
    }
  }
  local CurrentNPCID = NewspaperSystem:_GetCurrentPeriodPublishedNPCID()
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_uses_only_current_published_issue", 502 == CurrentNPCID) and bAllPassed
  local CallCount = FakeInstanceSystemModule.CallCount
  NewspaperSystem:_SyncNPCFlowFilter()
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_sends_one_id_to_instance_filter", FakeInstanceSystemModule.CallCount == CallCount + 1 and 1 == #FakeInstanceSystemModule.IDs and 502 == FakeInstanceSystemModule.IDs[1]) and bAllPassed
  NewspaperSystem._PeriodStartTimestamp = 1200
  NewspaperSystem._PeriodDurationSeconds = 60
  NewspaperSystem._bPeriodConfigLoaded = true
  NewspaperSystem._bPeriodConfigValid = true
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_expiration_uses_exact_period_boundary", false == NewspaperSystem:_IsCachedPeriodExpired(1919) and NewspaperSystem:_IsCachedPeriodExpired(1920) == true) and bAllPassed
  NewspaperSystem._PeriodStartTimestamp = nil
  NewspaperSystem._IsCachedPeriodExpired = s_UINT_FNW_Newspaper.TestCachedPeriodExpired
  NewspaperSystem._FakePeriodExpired = true
  CallCount = FakeInstanceSystemModule.CallCount
  local ExpiredNPCID = NewspaperSystem:_GetCurrentPeriodPublishedNPCID()
  NewspaperSystem:_SyncNPCFlowFilter()
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_clears_expired_issue_before_full_response", nil == ExpiredNPCID and FakeInstanceSystemModule.CallCount == CallCount + 1 and 0 == #FakeInstanceSystemModule.IDs and NewspaperSystem._bExpiredNPCFlowCleared) and bAllPassed
  NewspaperSystem._FakePeriodExpired = nil
  NewspaperSystem:_SyncNPCFlowFilter()
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_waits_for_valid_server_time", 0 == #FakeInstanceSystemModule.IDs and NewspaperSystem._bNPCFlowNeedsTimeSync) and bAllPassed
  NewspaperSystem._FakePeriodExpired = false
  NewspaperSystem:_SyncNPCFlowFilter()
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_restores_current_issue_when_time_is_ready", 1 == #FakeInstanceSystemModule.IDs and 502 == FakeInstanceSystemModule.IDs[1] and not NewspaperSystem._bExpiredNPCFlowCleared and not NewspaperSystem._bNPCFlowNeedsTimeSync) and bAllPassed
  NewspaperSystem._IsCachedPeriodExpired = SavedSystem.IsCachedPeriodExpired
  NewspaperSystem._FakePeriodExpired = nil
  CallCount = FakeInstanceSystemModule.CallCount
  NewspaperSystem:OnAllDataRsp({
    result = 0,
    period_id = 12,
    start_time = 0,
    available_message_ids = {
      1001,
      1002,
      1003,
      1004
    },
    news_history = {
      {
        period_id = 11,
        message_ids = {
          1002,
          1001,
          1003,
          1004
        },
        feedback_config_ids = {
          3011,
          3021,
          3001,
          3002
        }
      }
    }
  })
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_clears_when_full_response_has_only_previous_issue", FakeInstanceSystemModule.CallCount == CallCount + 1 and "table" == type(FakeInstanceSystemModule.IDs) and 0 == #FakeInstanceSystemModule.IDs) and bAllPassed
  CallCount = FakeInstanceSystemModule.CallCount
  NewspaperSystem:OnAllDataRsp({
    result = 0,
    period_id = 12,
    start_time = 0,
    available_message_ids = {
      1001,
      1002,
      1003,
      1004
    },
    news_history = {}
  })
  local EmptyNPCID = NewspaperSystem:_GetCurrentPeriodPublishedNPCID()
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_clears_when_no_issue_is_published", nil == EmptyNPCID and FakeInstanceSystemModule.CallCount == CallCount + 1 and FakeInstanceSystemModule.FilterType == UE.ESPLEExternalFilterType.Newspaper and "table" == type(FakeInstanceSystemModule.IDs) and 0 == #FakeInstanceSystemModule.IDs) and bAllPassed
  CallCount = FakeInstanceSystemModule.CallCount
  NewspaperSystem:OnPublishRsp({
    result = 0,
    issue = {
      period_id = 12,
      message_ids = {
        1001,
        1002,
        1003,
        1004
      },
      feedback_config_ids = {
        3011,
        3021,
        3001,
        3002
      }
    }
  })
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_updated_after_publish_success", FakeInstanceSystemModule.CallCount == CallCount + 1 and FakeInstanceSystemModule.FilterType == UE.ESPLEExternalFilterType.Newspaper and "table" == type(FakeInstanceSystemModule.IDs) and 1 == #FakeInstanceSystemModule.IDs and 501 == FakeInstanceSystemModule.IDs[1]) and bAllPassed
  CallCount = FakeInstanceSystemModule.CallCount
  local SavedNPCID = Data.TagByID[1].NpcId
  Data.TagByID[1].NpcId = nil
  NewspaperSystem:_SyncNPCFlowFilter()
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_clears_when_current_issue_npc_is_invalid", FakeInstanceSystemModule.CallCount == CallCount + 1 and "table" == type(FakeInstanceSystemModule.IDs) and 0 == #FakeInstanceSystemModule.IDs) and bAllPassed
  Data.TagByID[1].NpcId = SavedNPCID
  CallCount = FakeInstanceSystemModule.CallCount
  NewspaperSystem:OnAllDataRsp({
    result = 0,
    period_id = 13,
    start_time = 0,
    available_message_ids = {
      1001,
      1002,
      1003,
      1004
    },
    news_history = {
      {
        period_id = 12,
        message_ids = {
          1001,
          1002,
          1003,
          1004
        },
        feedback_config_ids = {
          3011,
          3021,
          3001,
          3002
        }
      }
    }
  })
  bAllPassed = self:_RecordLogicTest(Results, "npc_flow_clears_on_new_unpublished_period", FakeInstanceSystemModule.CallCount == CallCount + 1 and 13 == NewspaperSystem._PeriodID and "table" == type(FakeInstanceSystemModule.IDs) and 0 == #FakeInstanceSystemModule.IDs) and bAllPassed
  NewspaperSystem.GetOtherSubModule = SavedSystem.GetOtherSubModule
  NewspaperSystem._FakeInstanceSystemModule = nil
  NewspaperSystem._PeriodID = 9
  NewspaperSystem._History = {}
  NewspaperSystem._AvailableMessageIDs = {
    1001,
    1002,
    1003,
    1004
  }
  NewspaperSystem._AvailableMessageSet = {
    [1001] = true,
    [1002] = true,
    [1003] = true,
    [1004] = true
  }
  local MalformedIssueView = Data:BuildIssueView({
    period_id = "9",
    message_ids = 1001,
    feedback_config_ids = false
  })
  bAllPassed = self:_RecordLogicTest(Results, "malformed_history_is_reported_without_crashing", not MalformedIssueView.bValid and #MalformedIssueView.MissingMessageIDs == Config.SlotCount and #MalformedIssueView.MissingFeedbackConfigIDs == Config.SlotCount) and bAllPassed
  Data.ConfigValidationErrors = {}
  Data:_IndexConstTable({
    {
      ID = 1,
      Key = "First",
      Value = "1"
    },
    {
      ID = 1,
      Key = "Second",
      Value = "2"
    },
    {Key = "MissingID", Value = "3"}
  }, {}, "Test_Newspaper_Const")
  bAllPassed = self:_RecordLogicTest(Results, "const_rows_require_unique_ids", 2 == #Data.ConfigValidationErrors) and bAllPassed
  local AvailableRef = NewspaperSystem._AvailableMessageIDs
  local AvailableSetRef = NewspaperSystem._AvailableMessageSet
  local HistoryRef = NewspaperSystem._History
  NewspaperSystem:OnMessageAddNtf({message_id = 1001})
  NewspaperSystem:OnMessageAddNtf({message_id = 1001})
  bAllPassed = self:_RecordLogicTest(Results, "duplicate_message_notification_is_idempotent", NewspaperSystem._AvailableMessageIDs == AvailableRef and NewspaperSystem._AvailableMessageSet == AvailableSetRef and #NewspaperSystem._AvailableMessageIDs == Config.SlotCount) and bAllPassed
  NewspaperSystem:OnAllDataRsp({
    result = 0,
    period_id = 10,
    available_message_ids = {9001},
    news_history = {false}
  })
  bAllPassed = self:_RecordLogicTest(Results, "malformed_full_response_is_atomic", 9 == NewspaperSystem._PeriodID and NewspaperSystem._AvailableMessageIDs == AvailableRef and NewspaperSystem._AvailableMessageSet == AvailableSetRef and NewspaperSystem._History == HistoryRef) and bAllPassed
  NewspaperSystem._FakeTestReconcileRequestCount = 0
  NewspaperSystem.RequestAllData = s_UINT_FNW_Newspaper.TestRequestAllData
  NewspaperSystem:OnPublishRsp({result = 1})
  bAllPassed = self:_RecordLogicTest(Results, "server_rejection_preserves_state_and_syncs", 1 == NewspaperSystem._FakeTestReconcileRequestCount and NewspaperSystem._AvailableMessageIDs == AvailableRef and NewspaperSystem._AvailableMessageSet == AvailableSetRef and NewspaperSystem._History == HistoryRef) and bAllPassed
  NewspaperSystem._FakeTestReconcileRequestCount = 0
  NewspaperSystem:OnReconnectAck()
  local ReconnectedSlots = NewspaperSystem:GetSlotComposition()
  local bSlotsCleared = true
  for Slot = 1, Config.SlotCount do
    if ReconnectedSlots[Slot] ~= Config.EmptyMessageID then
      bSlotsCleared = false
      break
    end
  end
  bAllPassed = self:_RecordLogicTest(Results, "reconnect_discards_session_and_requests_authoritative_state", 1 == NewspaperSystem._FakeTestReconcileRequestCount and not NewspaperSystem._bCompositionActive and bSlotsCleared) and bAllPassed
  NewspaperSystem.GetOtherSubModule = s_UINT_FNW_Newspaper.TestGetOtherSubModule
  NewspaperSystem._FakeInstanceSystemModule = FakeInstanceSystemModule
  local PendingPayload = {
    message_ids = {
      1001,
      1002,
      1003,
      1004
    },
    feedback_config_ids = {
      3011,
      3021,
      3001,
      3002
    }
  }
  local RecoveryResponse = {
    result = 0,
    period_id = 9,
    start_time = 0,
    available_message_ids = {
      1001,
      1002,
      1003,
      1004
    },
    news_history = {}
  }
  local PublishEvents = {Count = 0}
  local PublishBindID = NewspaperSystem:RegisterOnPublishResult(PublishEvents, s_UINT_FNW_Newspaper.TestPublishResult)
  NewspaperSystem._PendingPublishPayload = PendingPayload
  NewspaperSystem._bPublishPending = true
  NewspaperSystem._Slots = _SP.DeepCopyTable(PendingPayload.message_ids, {})
  NewspaperSystem._bCompositionActive = true
  NewspaperSystem._FakeTestReconcileRequestCount = 0
  NewspaperSystem:OnEstablish({
    NetEventType = "SessionResumed"
  })
  bAllPassed = self:_RecordLogicTest(Results, "session_resumed_requests_full_and_keeps_pending_identity", 1 == NewspaperSystem._FakeTestReconcileRequestCount and not NewspaperSystem._bCompositionActive and NewspaperSystem._PendingPublishPayload == PendingPayload) and bAllPassed
  RecoveryResponse.available_message_ids = {}
  RecoveryResponse.news_history = {
    {
      period_id = 9,
      message_ids = _SP.DeepCopyTable(PendingPayload.message_ids, {}),
      feedback_config_ids = _SP.DeepCopyTable(PendingPayload.feedback_config_ids, {})
    }
  }
  NewspaperSystem:OnAllDataRsp(RecoveryResponse)
  bAllPassed = self:_RecordLogicTest(Results, "recovery_matches_archive_and_clears_pending", nil == NewspaperSystem._PendingPublishPayload and not NewspaperSystem._bPublishPending and not NewspaperSystem._bCompositionActive and NewspaperSystem:GetPublicationState().bPublished and 1 == PublishEvents.Count and PublishEvents.bSuccess) and bAllPassed
  NewspaperSystem._PendingPublishPayload = PendingPayload
  NewspaperSystem._bPublishPending = false
  local bPendingBegan, PendingBeginError = NewspaperSystem:BeginComposition()
  local bPendingRepublished, PendingPublishError = NewspaperSystem:Publish()
  bAllPassed = self:_RecordLogicTest(Results, "unconfirmed_payload_blocks_composition_and_resend", not bPendingBegan and PendingBeginError == "publish_pending" and not bPendingRepublished and PendingPublishError == "publish_pending") and bAllPassed
  RecoveryResponse.available_message_ids = {
    1001,
    1002,
    1003,
    1004
  }
  RecoveryResponse.news_history = {}
  NewspaperSystem:OnAllDataRsp(RecoveryResponse)
  local RecoveredSlots = NewspaperSystem:GetSlotComposition()
  local bRecoveredEditing = NewspaperSystem:RemoveMessage(1) and NewspaperSystem:PlaceMessage(1, 1001)
  bAllPassed = self:_RecordLogicTest(Results, "unconsumed_payload_restores_original_slots_and_allows_editing", nil == NewspaperSystem._PendingPublishPayload and not NewspaperSystem._bPublishPending and NewspaperSystem:IsCompositionActive() and RecoveredSlots[1] == PendingPayload.message_ids[1] and RecoveredSlots[2] == PendingPayload.message_ids[2] and RecoveredSlots[3] == PendingPayload.message_ids[3] and RecoveredSlots[4] == PendingPayload.message_ids[4] and bRecoveredEditing and 1 == PublishEvents.Count) and bAllPassed
  NewspaperSystem:EndComposition()
  NewspaperSystem._PendingPublishPayload = PendingPayload
  NewspaperSystem._bPublishPending = true
  RecoveryResponse.available_message_ids = {
    1001,
    1002,
    1003
  }
  NewspaperSystem:OnAllDataRsp(RecoveryResponse)
  bAllPassed = self:_RecordLogicTest(Results, "missing_archive_and_message_stays_unconfirmed", NewspaperSystem._PendingPublishPayload == PendingPayload and NewspaperSystem:GetPublicationState().bPublishing) and bAllPassed
  local NewPendingPayload = {
    message_ids = {
      1002,
      1001,
      1003,
      1004
    },
    feedback_config_ids = {
      3012,
      3022,
      3001,
      3002
    }
  }
  NewspaperSystem._PendingPublishPayload = NewPendingPayload
  NewspaperSystem._bPublishPending = true
  NewspaperSystem._Slots = _SP.DeepCopyTable(NewPendingPayload.message_ids, {})
  NewspaperSystem._bCompositionActive = true
  NewspaperSystem._AvailableMessageIDs = {
    1001,
    1002,
    1003,
    1004,
    1101,
    1102,
    1103,
    1104
  }
  NewspaperSystem._AvailableMessageSet = {
    [1001] = true,
    [1002] = true,
    [1003] = true,
    [1004] = true,
    [1101] = true,
    [1102] = true,
    [1103] = true,
    [1104] = true
  }
  NewspaperSystem:OnPublishRsp({
    result = 0,
    issue = {
      period_id = 9,
      message_ids = {
        1101,
        1102,
        1103,
        1104
      },
      feedback_config_ids = {
        3011,
        3021,
        3001,
        3002
      }
    }
  })
  bAllPassed = self:_RecordLogicTest(Results, "late_old_success_keeps_new_pending_and_composition", NewspaperSystem._PendingPublishPayload == NewPendingPayload and NewspaperSystem._bPublishPending and NewspaperSystem._bCompositionActive and NewspaperSystem._Slots[1] == 1002 and NewspaperSystem._History[1].message_ids[1] == 1101 and not NewspaperSystem._AvailableMessageSet[1101] and 1 == PublishEvents.Count) and bAllPassed
  NewspaperSystem._FakeTestReconcileRequestCount = 0
  NewspaperSystem:OnPublishRsp({result = 1})
  bAllPassed = self:_RecordLogicTest(Results, "late_failure_keeps_new_pending_and_queries", NewspaperSystem._PendingPublishPayload == NewPendingPayload and NewspaperSystem._bPublishPending and 1 == NewspaperSystem._FakeTestReconcileRequestCount) and bAllPassed
  NewspaperSystem:OnPublishRsp({
    result = 0,
    issue = {
      period_id = 9,
      message_ids = _SP.DeepCopyTable(NewPendingPayload.message_ids, {}),
      feedback_config_ids = _SP.DeepCopyTable(NewPendingPayload.feedback_config_ids, {})
    }
  })
  bAllPassed = self:_RecordLogicTest(Results, "matching_success_finishes_current_pending", nil == NewspaperSystem._PendingPublishPayload and not NewspaperSystem._bPublishPending and not NewspaperSystem._bCompositionActive and 3 == PublishEvents.Count and PublishEvents.bSuccess) and bAllPassed
  NewspaperSystem:UnRegisterOnPublishResult(PublishBindID)
  math.random = OriginalRandom
  Data.PMessageByID = SavedData.PMessageByID
  Data.CMessageByID = SavedData.CMessageByID
  Data.SourceByID = SavedData.SourceByID
  Data.TagByID = SavedData.TagByID
  Data.MessagePicSlotSet = SavedData.MessagePicSlotSet
  Data.GreenCommentByTagLevel = SavedData.GreenCommentByTagLevel
  Data.FeedbackByTag = SavedData.FeedbackByTag
  Data.FeedbackByID = SavedData.FeedbackByID
  Data.ConfigValidationErrors = SavedData.ConfigValidationErrors
  Data._IndexValidationErrors = SavedData.IndexValidationErrors
  NewspaperSystem._PeriodID = SavedSystem.PeriodID
  NewspaperSystem._PeriodStartTimestamp = SavedSystem.PeriodStartTimestamp
  NewspaperSystem._PeriodDurationSeconds = SavedSystem.PeriodDurationSeconds
  NewspaperSystem._bPeriodConfigLoaded = SavedSystem.PeriodConfigLoaded
  NewspaperSystem._bPeriodConfigValid = SavedSystem.PeriodConfigValid
  NewspaperSystem._NextPeriodSyncTimestamp = SavedSystem.NextPeriodSyncTimestamp
  NewspaperSystem._bExpiredNPCFlowCleared = SavedSystem.ExpiredNPCFlowCleared
  NewspaperSystem._bNPCFlowNeedsTimeSync = SavedSystem.NPCFlowNeedsTimeSync
  NewspaperSystem._NextNPCFlowRetryTimestamp = SavedSystem.NextNPCFlowRetryTimestamp
  NewspaperSystem._LastNPCFlowSyncInfo = SavedSystem.LastNPCFlowSyncInfo
  NewspaperSystem._AvailableMessageIDs = SavedSystem.AvailableMessageIDs
  NewspaperSystem._AvailableMessageSet = SavedSystem.AvailableMessageSet
  NewspaperSystem._History = SavedSystem.History
  NewspaperSystem._Slots = SavedSystem.Slots
  NewspaperSystem._bCompositionActive = SavedSystem.CompositionActive
  NewspaperSystem._bFullDataRequestPending = SavedSystem.FullRequestPending
  NewspaperSystem._bPublishPending = SavedSystem.PublishPending
  NewspaperSystem._PendingPublishPayload = SavedSystem.PendingPayload
  NewspaperSystem._InitialDataWaitingHandle = SavedSystem.InitialDataWaitingHandle
  NewspaperSystem.OnMessageDataUpdatedDelegate = SavedSystem.MessageDelegate
  NewspaperSystem.OnPeriodChangedDelegate = SavedSystem.PeriodDelegate
  NewspaperSystem.OnCompositionChangedDelegate = SavedSystem.CompositionDelegate
  NewspaperSystem.OnCommentResultDelegate = SavedSystem.CommentDelegate
  NewspaperSystem.OnPublishResultDelegate = SavedSystem.PublishDelegate
  if nil == SavedSystem.RequestAllData then
    NewspaperSystem.RequestAllData = nil
  else
    NewspaperSystem.RequestAllData = SavedSystem.RequestAllData
  end
  NewspaperSystem.GetOtherSubModule = SavedSystem.GetOtherSubModule
  NewspaperSystem._IsCachedPeriodExpired = SavedSystem.IsCachedPeriodExpired
  NewspaperSystem._FakeInstanceSystemModule = nil
  NewspaperSystem._FakePeriodExpired = nil
  NewspaperSystem._FakeTestReconcileRequestCount = nil
  _SP.Logger.LogFormat("[NewspaperTest] %s (%d/%d checks passed)", bAllPassed and "PASSED" or "FAILED", self:_CountPassedTests(Results), #Results)
  return bAllPassed, Results
end

function s_UINT_FNW_Newspaper:_RecordLogicTest(Results, Name, bPassed)
  Results[#Results + 1] = {
    Name = Name,
    Passed = true == bPassed
  }
  _SP.Logger.LogFormat("[NewspaperTest] %s: %s", Name, bPassed and "PASS" or "FAIL")
  return true == bPassed
end

function s_UINT_FNW_Newspaper:_CountPassedTests(Results)
  local Count = 0
  for _, Result in ipairs(Results) do
    if Result.Passed then
      Count = Count + 1
    end
  end
  return Count
end

function s_UINT_FNW_Newspaper.RandomFirst(MinValue)
  return MinValue
end

function s_UINT_FNW_Newspaper.RandomLast(_, MaxValue)
  return MaxValue
end

function s_UINT_FNW_Newspaper.TestRequestAllData(NewspaperSystem)
  NewspaperSystem._FakeTestReconcileRequestCount = NewspaperSystem._FakeTestReconcileRequestCount + 1
  return true
end

function s_UINT_FNW_Newspaper.TestPublishResult(Listener, bSuccess)
  Listener.Count = Listener.Count + 1
  Listener.bSuccess = bSuccess
end

function s_UINT_FNW_Newspaper.TestGetOtherSubModule(NewspaperSystem, Name)
  if "InstanceSystemModule" == Name then
    return NewspaperSystem._FakeInstanceSystemModule
  end
  return nil
end

function s_UINT_FNW_Newspaper.TestCachedPeriodExpired(NewspaperSystem)
  return NewspaperSystem._FakePeriodExpired
end

function s_UINT_FNW_Newspaper.TestUpdateExternalFilterInfo(InstanceSystemModule, FilterType, IDs)
  InstanceSystemModule.CallCount = (InstanceSystemModule.CallCount or 0) + 1
  InstanceSystemModule.FilterType = FilterType
  InstanceSystemModule.IDs = _SP.DeepCopyTable(IDs, {})
  return true
end

return s_UINT_FNW_Newspaper
