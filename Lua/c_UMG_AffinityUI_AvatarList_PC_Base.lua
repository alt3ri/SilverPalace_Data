local c_UMG_AffinityUI_AvatarList_PC_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_AvatarList_PC_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AvatarList_PC_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_AvatarList_PC_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AvatarList_PC_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_AvatarList_PC_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AvatarList_PC_Base:OnShow Please override this function on Controller")
end

function c_UMG_AffinityUI_AvatarList_PC_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AvatarList_PC_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AffinityUI_AvatarList_PC_Base:BindEvent_Button_SelectCharacter_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AvatarList_PC_Base:BindEvent_Button_SelectCharacter_OnClicked Please override this function on Controller")
end

return c_UMG_AffinityUI_AvatarList_PC_Base
