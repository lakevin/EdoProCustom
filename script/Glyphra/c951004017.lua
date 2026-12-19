--Glyphra Inscription
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,0))
	e:SetCategory(CATEGORY_SEARCH|CATEGORY_TOHAND)
	e:SetType(EFFECT_TYPE_ACTIVATE)
	e:SetCode(EVENT_FREE_CHAIN)
	e:SetCountLimit(1,{id,0})
	e:SetTarget(Glyphra.SearchTarget(s.filter))
	e:SetOperation(Glyphra.SearchOperation(s.filter))
	c:RegisterEffect(e)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(Cost.SelfBanish)
	e2:SetTarget(s.returntarget)
	e2:SetOperation(s.returnoperation)
	c:RegisterEffect(e2)
end
s.listed_series={Glyphra.SET}
function s.filter(c)
	return Glyphra.IsMonsterCard(c) and c:IsAbleToHand()
end
function s.returnfilter(c)
	return Glyphra.IsLinkCard(c) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToDeck()
end
function s.returntarget(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE|LOCATION_SZONE) and s.returnfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.returnfilter,tp,LOCATION_GRAVE|LOCATION_SZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
	local g=Duel.SelectTarget(tp,s.returnfilter,tp,LOCATION_GRAVE|LOCATION_SZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,tp,LOCATION_EXTRA)
end
function s.returnoperation(e,tp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and s.returnfilter(tc) then Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
end
