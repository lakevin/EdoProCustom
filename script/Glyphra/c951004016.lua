--Glyphra Hierophant
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,0))
	e:SetCategory(CATEGORY_ATKCHANGE)
	e:SetType(EFFECT_TYPE_QUICK_O)
	e:SetCode(EVENT_CHAINING)
	e:SetRange(LOCATION_MZONE)
	e:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e:SetCountLimit(1,id)
	e:SetCondition(function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp end)
	e:SetTarget(s.target)
	e:SetOperation(s.operation)
	c:RegisterEffect(e)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(function(e) return e:GetHandler():IsReason(REASON_MATERIAL) and e:GetHandler():IsReason(REASON_LINK) end)
	e2:SetTarget(Glyphra.FragmentTokenTarget)
	e2:SetOperation(s.tokenoperation)
	c:RegisterEffect(e2)
end
s.listed_names={Glyphra.TOKEN}
function s.tokenoperation(e,tp)
	Glyphra.SummonFragmentToken(e,tp,POS_FACEUP_DEFENSE)
end
s.listed_series={Glyphra.SET}
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and Glyphra.IsLinkMonster(chkc) end
	if chk==0 then return Duel.IsExistingTarget(Glyphra.IsLinkMonster,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATKDEF)
	Duel.SelectTarget(tp,Glyphra.IsLinkMonster,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.operation(e,tp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) or not Glyphra.IsLinkMonster(tc) then return end
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(tc:GetLink()*500)
	e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
	tc:RegisterEffect(e1)
	if tc:GetLink()<4 then return end
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetValue(function(e,te) return te:IsActivated() and te:GetOwnerPlayer()~=e:GetOwnerPlayer() end)
	e2:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
	tc:RegisterEffect(e2)
end
