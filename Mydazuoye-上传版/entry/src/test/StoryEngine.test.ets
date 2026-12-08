import { describe, expect, it } from '@ohos/hypium';
import { CLUES, ENDINGS, findNode, STORY } from '../main/ets/model/StoryData';
import { cloneSnapshot, decodeBook, makeSlot, newBook, newSnapshot, StoryEngine, storyTime, validSnapshot } from '../main/ets/model/StoryEngine';

function act(engine: StoryEngine, id: string): void {
  const result = engine.choose(id);
  expect(result.ok).assertTrue();
}

function toFinal(): StoryEngine {
  const engine = new StoryEngine(); engine.begin(); act(engine, 'open');
  engine.inspect('bag'); act(engine, 'ask_lin'); act(engine, 'show_letter'); engine.inspect('notice');
  act(engine, 'tea'); act(engine, 'listen'); act(engine, 'promise'); act(engine, 'use_key');
  engine.inspect('books'); act(engine, 'lock'); expect(engine.solve('0317').ok).assertTrue();
  act(engine, 'share_tape'); act(engine, 'tunnel'); engine.inspect('chalk'); act(engine, 'east');
  act(engine, 'help_lin'); engine.inspect('desk'); act(engine, 'radio'); expect(engine.solve('-.-').ok).assertTrue();
  act(engine, 'hear_shen'); act(engine, 'decide');
  return engine;
}

export default function storyEngineTests(): void {
  describe('StoryEngine', () => {
    it('normal_freshStartReceivesLetter', 0, () => {
      const engine = new StoryEngine();
      expect(engine.snapshot().started).assertFalse(); engine.begin();
      expect(engine.snapshot().clues.includes('letter')).assertTrue();
      expect(engine.snapshot().minutes).assertEqual(0);
      expect(engine.current().id).assertEqual('letter');
    });
    it('normal_fullJourneyUnlocksDawnWithTwelveClues', 0, () => {
      const engine = toFinal();
      expect(engine.snapshot().clues.length).assertEqual(12);
      expect(engine.snapshot().minutes <= 90).assertTrue();
      act(engine, 'perfect'); expect(engine.current().ending).assertEqual('dawn');
    });
    it('normal_distinctChoicesProduceEchoHomeAndSilence', 0, () => {
      const ready = toFinal().snapshot();
      const echo = new StoryEngine(ready); act(echo, 'broadcast'); expect(echo.current().ending).assertEqual('echo');
      const home = new StoryEngine(ready); act(home, 'reunion'); expect(home.current().ending).assertEqual('home');
      const silent = new StoryEngine(ready); act(silent, 'silent'); expect(silent.current().ending).assertEqual('silence');
    });
    it('normal_soloRouteAndForcedBoxRemainPlayable', 0, () => {
      const engine = new StoryEngine(); engine.begin();
      ['open', 'to_harbour', 'alone', 'rush', 'leave_tea', 'window', 'lock', 'force_box', 'hold_tape', 'coast',
        'enter_tower', 'seek_sister', 'only_address', 'reunion'].forEach((id: string) => { act(engine, id); });
      expect(engine.current().ending).assertEqual('home');
      expect(engine.snapshot().flags.includes('forcedBox')).assertTrue();
      expect(engine.snapshot().clues.includes('tape')).assertTrue();
    });
    it('normal_keyAndTrustAreRealConditions', 0, () => {
      const engine = new StoryEngine(); engine.begin();
      ['open', 'to_harbour', 'alone', 'rush', 'leave_tea'].forEach((id: string) => { act(engine, id); });
      expect(engine.choose('use_key').ok).assertFalse();
      expect(engine.current().id).assertEqual('archive_gate');
      expect(engine.current().choices.some((c) => c.id === 'window')).assertTrue();
    });
    it('boundary_midnightExactlyAllowsFinalBroadcast', 0, () => {
      const ready = toFinal().snapshot(); ready.minutes = 90;
      const engine = new StoryEngine(ready); act(engine, 'perfect');
      expect(engine.current().ending).assertEqual('dawn');
    });
    it('boundary_oneMinutePastMidnightChangesEnding', 0, () => {
      const ready = toFinal().snapshot(); ready.minutes = 90;
      const engine = new StoryEngine(ready); act(engine, 'radio_again');
      expect(engine.current().ending).assertEqual('tide');
    });
    it('boundary_trustTwoLocksThreeUnlocks', 0, () => {
      const ready = toFinal().snapshot(); ready.trust = 2;
      const low = new StoryEngine(ready); expect(low.choose('perfect').ok).assertFalse();
      ready.trust = 3; const enough = new StoryEngine(ready); act(enough, 'perfect');
      expect(enough.current().ending).assertEqual('dawn');
    });
    it('normal_missingTapeLocksBothBroadcastOptions', 0, () => {
      const ready = toFinal().snapshot(); ready.clues = ready.clues.filter((id) => id !== 'tape');
      const engine = new StoryEngine(ready);
      expect(engine.choose('perfect').ok).assertFalse(); expect(engine.choose('broadcast').ok).assertFalse();
      act(engine, 'reunion'); expect(engine.current().ending).assertEqual('home');
    });
    it('boundary_courageTwoLocksPerfectThreeUnlocks', 0, () => {
      const ready = toFinal().snapshot(); ready.courage = 2;
      const low = new StoryEngine(ready); expect(low.choose('perfect').ok).assertFalse();
      expect(low.choose('broadcast').ok).assertTrue();
      ready.courage = 3; const enough = new StoryEngine(ready); act(enough, 'perfect');
      expect(enough.current().ending).assertEqual('dawn');
    });
    it('normal_radioMustActuallyBeConnected', 0, () => {
      const ready = toFinal().snapshot(); ready.flags = ready.flags.filter((id) => id !== 'radioReady');
      const engine = new StoryEngine(ready); expect(engine.choose('broadcast').ok).assertFalse();
      act(engine, 'radio_again'); expect(engine.solve('-.-').ok).assertTrue();
      expect(engine.snapshot().flags.includes('radioReady')).assertTrue();
    });
    it('boundary_repeatedInvestigationIsIdempotent', 0, () => {
      const engine = new StoryEngine(); engine.begin(); act(engine, 'open');
      expect(engine.inspect('bag').ok).assertTrue(); const once = engine.snapshot();
      expect(engine.inspect('bag').ok).assertFalse();
      expect(JSON.stringify(engine.snapshot())).assertEqual(JSON.stringify(once));
    });
    it('abnormal_wrongPuzzleCostsTimeButNeverFabricatesClues', 0, () => {
      const ready = toFinal().snapshot(); ready.nodeId = 'archive_puzzle';
      ready.clues = ready.clues.filter((id) => id !== 'tape');
      const engine = new StoryEngine(ready);
      expect(engine.solve('9999').ok).assertFalse(); expect(engine.snapshot().minutes).assertEqual(ready.minutes + 2);
      expect(engine.snapshot().puzzleAttempts).assertEqual(1); expect(engine.snapshot().clues.includes('tape')).assertFalse();
      expect(engine.solve('0317').ok).assertTrue(); expect(engine.snapshot().clues.includes('tape')).assertTrue();
    });
    it('abnormal_malformedPuzzleInputDoesNotConsumeTime', 0, () => {
      const ready = toFinal().snapshot(); ready.nodeId = 'archive_puzzle';
      const engine = new StoryEngine(ready);
      ['', '17', 'abcd', '０３１７', '03170'].forEach((answer: string) => { expect(engine.solve(answer).ok).assertFalse(); });
      expect(engine.snapshot().minutes).assertEqual(ready.minutes);
    });
    it('normal_signalChecksOrderNotOnlyNumberOfPresses', 0, () => {
      const ready = toFinal().snapshot(); ready.nodeId = 'tower_puzzle';
      ready.flags = ready.flags.filter((id) => id !== 'radioReady');
      const engine = new StoryEngine(ready);
      expect(engine.solve('.--').ok).assertFalse(); expect(engine.snapshot().flags.includes('radioReady')).assertFalse();
      expect(engine.solve('-.-').ok).assertTrue(); expect(engine.snapshot().flags.includes('radioReady')).assertTrue();
    });
    it('abnormal_invalidActionPreservesState', 0, () => {
      const engine = new StoryEngine(); engine.begin(); const before = JSON.stringify(engine.snapshot());
      expect(engine.choose('perfect').ok).assertFalse(); expect(engine.inspect('not-here').ok).assertFalse();
      expect(engine.solve('0317').ok).assertFalse(); expect(JSON.stringify(engine.snapshot())).assertEqual(before);
    });
    it('boundary_finishedStoryCannotBeMutated', 0, () => {
      const engine = toFinal(); act(engine, 'perfect'); const before = JSON.stringify(engine.snapshot());
      expect(engine.choose('open').ok).assertFalse(); expect(engine.inspect('desk').ok).assertFalse();
      expect(engine.solve('-.-').ok).assertFalse(); expect(JSON.stringify(engine.snapshot())).assertEqual(before);
    });
    it('restore_roundTripPreservesBranchInventoryAndHistory', 0, () => {
      const engine = toFinal(); const book = newBook(); book.current = engine.snapshot();
      const decoded = decodeBook(JSON.stringify(book)); expect(decoded !== undefined).assertTrue();
      if (decoded) {
        const restored = new StoryEngine(decoded.current);
        expect(JSON.stringify(restored.snapshot())).assertEqual(JSON.stringify(engine.snapshot()));
        act(restored, 'reunion'); expect(restored.current().ending).assertEqual('home');
      }
    });
    it('restore_manualSlotDoesNotTrackActiveProgress', 0, () => {
      const engine = toFinal(); const slot = makeSlot(1, engine.snapshot(), 1800000000000);
      expect(slot !== undefined).assertTrue(); act(engine, 'perfect');
      if (slot) {
        expect(slot.state.nodeId).assertEqual('final_choice');
        const restored = new StoryEngine(slot.state); act(restored, 'reunion');
        expect(restored.current().ending).assertEqual('home'); expect(engine.current().ending).assertEqual('dawn');
      }
    });
    it('restore_snapshotIsDeeplyIndependent', 0, () => {
      const engine = toFinal(); const copy = engine.snapshot();
      copy.clues.pop(); copy.history[0].text = 'changed'; copy.flags.length = 0;
      expect(engine.snapshot().clues.length).assertEqual(12);
      expect(engine.snapshot().history[0].text === 'changed').assertFalse();
      expect(engine.snapshot().flags.includes('radioReady')).assertTrue();
    });
    it('abnormal_corruptAndUnsupportedSaveRejected', 0, () => {
      ['{', 'null', '[]', '{}', '{"version":99}'].forEach((raw: string) => { expect(decodeBook(raw) === undefined).assertTrue(); });
      const book = newBook(); book.current = toFinal().snapshot(); book.current.nodeId = 'unknown';
      expect(decodeBook(JSON.stringify(book)) === undefined).assertTrue();
    });
    it('abnormal_tamperedNumbersInventoryAndSlotsRejected', 0, () => {
      const state = toFinal().snapshot();
      const negatives = cloneSnapshot(state); negatives.minutes = -1; expect(validSnapshot(negatives)).assertFalse();
      const overflow = cloneSnapshot(state); overflow.trust = 6; expect(validSnapshot(overflow)).assertFalse();
      const unknown = cloneSnapshot(state); unknown.clues.push('fake'); expect(validSnapshot(unknown)).assertFalse();
      const duplicates = cloneSnapshot(state); duplicates.clues.push('tape'); expect(validSnapshot(duplicates)).assertFalse();
      expect(makeSlot(0, state, 1800000000000) === undefined).assertTrue();
      expect(makeSlot(4, state, 1800000000000) === undefined).assertTrue();
      expect(makeSlot(1, newSnapshot(), 1800000000000) === undefined).assertTrue();
      const slot = makeSlot(1, state, 1800000000000);
      if (slot) { const book = newBook(); book.slots = [slot, slot]; expect(decodeBook(JSON.stringify(book)) === undefined).assertTrue(); }
    });
    it('normal_storyGraphHasNoBrokenLinksOrUnknownClues', 0, () => {
      const ids = STORY.map((n) => n.id);
      expect(new Set(ids).size).assertEqual(ids.length);
      STORY.forEach((node) => {
        expect(node.chapter >= 0 && node.chapter < 6).assertTrue();
        expect(node.ending !== '' || node.choices.length > 0).assertTrue();
        node.choices.forEach((c) => {
          expect(ids.includes(c.next)).assertTrue();
          c.clues.concat(c.requires).forEach((id) => { expect(CLUES.some((clue) => clue.id === id)).assertTrue(); });
        });
        node.hotspots.forEach((h) => { expect(CLUES.some((clue) => clue.id === h.clue)).assertTrue(); });
      });
      ENDINGS.forEach((e) => { expect(STORY.some((n) => n.ending === e.id)).assertTrue(); });
    });
    it('boundary_clockWrapsAtMidnight', 0, () => {
      expect(storyTime(0)).assertEqual('22:30'); expect(storyTime(89)).assertEqual('23:59');
      expect(storyTime(90)).assertEqual('00:00'); expect(storyTime(91)).assertEqual('00:01');
    });
  });
}
