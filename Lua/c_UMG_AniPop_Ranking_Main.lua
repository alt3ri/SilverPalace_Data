local c_UMG_AniPop_Ranking_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AniPop_Ranking_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
end

function c_UMG_AniPop_Ranking_Main:OnUnInitialize()
end

function c_UMG_AniPop_Ranking_Main:OnShow()
  self.Handle_RankList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_RankingList.BP_OnEntryInitialized, self, self.RefreshRankList)
  self.Handle_RankListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_RankingList.BP_OnEntryReleased, self, self.ReleasedRankList)
end

function c_UMG_AniPop_Ranking_Main:OnHidden()
  if self.Handle_RankList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_RankList)
    self.Handle_RankList = nil
  end
  if self.Handle_RankListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Handle_RankListReleased)
    self.Handle_RankListReleased = nil
  end
end

function c_UMG_AniPop_Ranking_Main:RefreshRank()
  local RankData
  local DataCount = _SP.SPUtil.CountTableNum(RankData)
  self.WidgetBP.UniFallView_RankingList:BP_SetListItems(DataCount)
end

function c_UMG_AniPop_Ranking_Main:RefreshRankList(delegateID, itemIndex, ItemListChild)
  local CurRankItemData
  self:InitSingleRankItem(CurRankItemData, ItemListChild)
end

function c_UMG_AniPop_Ranking_Main:ReleasedRankList(delegateID, itemIndex, ItemListChild)
end

function c_UMG_AniPop_Ranking_Main:RefreshSelfRankItem()
  self:InitSingleRankItem(nil, self.WidgetBP.RankingListSelf)
end

function c_UMG_AniPop_Ranking_Main:InitSingleRankItem(RankItemData, ItemWidget)
  local Profile = nil ~= RankItemData and RankItemData.Profile or nil
  if type(Profile) ~= "table" or nil == ItemWidget then
    _SP.Logger.LogWarn("[c_UMG_AniPop_Ranking_Main:InitSingleRankItem] RankItemData/ItemWidget invalid")
    return
  end
  local PlayerHead = ItemWidget.PlayerHead
  if nil ~= PlayerHead then
    local HeadIconRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadIconTable, tonumber(Profile.HeadIconID) or 0)
    local HeadIconPath = nil ~= HeadIconRow and HeadIconRow.AssetPath or nil
    if type(HeadIconPath) == "string" and "" ~= HeadIconPath then
      self:LoadIcon(HeadIconPath, self, self.OnRankItemIconLoaded, PlayerHead.Img_PlayerHead)
    end
    local HeadFrameRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadFrameTable, tonumber(Profile.HeadFrameID) or 0)
    local HeadFramePath = nil ~= HeadFrameRow and HeadFrameRow.AssetPath or nil
    if type(HeadFramePath) == "string" and "" ~= HeadFramePath then
      self:LoadIcon(HeadFramePath, self, self.OnRankItemIconLoaded, PlayerHead.Img_Frame)
    end
  end
  local LevelWidget = ItemWidget.Text_Level or nil ~= PlayerHead and PlayerHead.Text_Level or nil
  if nil ~= LevelWidget then
    LevelWidget:SetText(tostring(Profile.Level or 0))
  end
  if nil ~= ItemWidget.Text_PlayerName then
    ItemWidget.Text_PlayerName:SetText(Profile:GetNameWithCode())
  end
  self:FormatRankItemOnlineState(RankItemData, ItemWidget)
end

function c_UMG_AniPop_Ranking_Main:FormatRankItemOnlineState(RankItemData, ItemWidget)
  local OnlineState = ItemWidget.OnlineState
  if nil == OnlineState then
    return
  end
  local OnlineController = self.ViewModel:GetWidgetLuaObjectByUserWidget(OnlineState)
  if nil == OnlineController then
    _SP.Logger.LogWarn("[c_UMG_AniPop_Ranking_Main:FormatRankItemOnlineState] OnlineState controller missing")
    return
  end
  OnlineController:FormatView({Data = RankItemData})
end

function c_UMG_AniPop_Ranking_Main:OnRankItemIconLoaded(Texture, ImgWidget)
  if nil ~= Texture and nil ~= ImgWidget then
    ImgWidget:SetBrushFromTexture(Texture)
  end
end

return c_UMG_AniPop_Ranking_Main
