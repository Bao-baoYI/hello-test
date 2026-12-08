import { describe, expect, it } from '@ohos/hypium';
import { DOCK, GATE, shortestPath } from '../main/ets/model/FloorPlan';
import { decodeSnapshot, defaultRules, displayedPath, EventKind, PatrolEngine, Phase } from '../main/ets/model/PatrolEngine';

function advanceUntil(engine: PatrolEngine, phase: Phase, limit: number = 80): void {
  for (let step = 0; step < limit && engine.snapshot().phase !== phase; step++) {
    engine.advance();
  }
}

export default function patrolEngineTests(): void {
  describe('PatrolEngine', () => {
    it('normal_completesOrderedRoute', 0, () => {
      const engine = new PatrolEngine();
      expect(engine.setRoute([57, 2])).assertTrue();
      expect(engine.start()).assertTrue();
      advanceUntil(engine, Phase.Done);
      const result = engine.snapshot();
      const visits = result.events.filter((event) => event.kind === EventKind.Checkpoint).reverse();
      expect(result.phase).assertEqual(Phase.Done);
      expect(result.visited).assertEqual(2);
      expect(result.cell).assertEqual(2);
      expect(visits[0].text).assertContain('借阅台');
      expect(visits[1].text).assertContain('北阅览区');
    });

    it('normal_returnsAndResumesFromSavedCheckpoint', 0, () => {
      const engine = new PatrolEngine();
      engine.start();
      while (engine.snapshot().visited < 1) engine.advance();
      expect(engine.setBattery(24)).assertTrue();
      engine.advance();
      expect(engine.snapshot().phase).assertEqual(Phase.Return);
      advanceUntil(engine, Phase.Charge);
      expect(engine.snapshot().cell).assertEqual(DOCK);
      advanceUntil(engine, Phase.Patrol);
      expect(engine.snapshot().battery >= 80).assertTrue();
      expect(engine.snapshot().visited).assertEqual(1);
      advanceUntil(engine, Phase.Done);
      expect(engine.snapshot().visited).assertEqual(3);
    });

    it('normal_detoursWithoutCrossingBlockedGate', 0, () => {
      const engine = new PatrolEngine();
      expect(shortestPath(DOCK, 2).includes(GATE)).assertTrue();
      engine.toggleGate();
      const detour = displayedPath(engine.snapshot());
      expect(detour.length > 0 && !detour.includes(GATE)).assertTrue();
      engine.start();
      advanceUntil(engine, Phase.Done);
      expect(engine.snapshot().visited).assertEqual(3);
      expect(engine.snapshot().events.some((event) => event.text.includes('重算绕行'))).assertTrue();
    });

    it('normal_waitsAndContinuesWhenGateClears', 0, () => {
      const engine = new PatrolEngine();
      const rules = defaultRules();
      rules.detour = false;
      engine.setRules(rules);
      engine.toggleGate();
      engine.start();
      engine.advance();
      engine.advance();
      expect(engine.snapshot().waiting).assertTrue();
      expect(engine.snapshot().cell).assertEqual(DOCK);
      expect(engine.snapshot().battery).assertEqual(100);
      engine.toggleGate();
      engine.advance();
      expect(engine.snapshot().waiting).assertFalse();
      expect(engine.snapshot().cell !== DOCK).assertTrue();
    });

    it('boundary_equalReturnThresholdDoesNotFire', 0, () => {
      const engine = new PatrolEngine();
      engine.setBattery(25);
      engine.start();
      engine.advance();
      expect(engine.snapshot().phase).assertEqual(Phase.Patrol);
      expect(engine.snapshot().battery).assertEqual(24);
      engine.advance();
      expect(engine.snapshot().phase).assertEqual(Phase.Charge);
      expect(engine.snapshot().events.some((event) => event.kind === EventKind.Rule)).assertTrue();
    });

    it('boundary_equalChargeThresholdResumes', 0, () => {
      const engine = new PatrolEngine();
      engine.setBattery(24);
      engine.start();
      engine.advance();
      for (let step = 0; step < 6; step++) engine.advance();
      expect(engine.snapshot().battery).assertEqual(72);
      expect(engine.snapshot().phase).assertEqual(Phase.Charge);
      engine.advance();
      expect(engine.snapshot().battery).assertEqual(80);
      expect(engine.snapshot().phase).assertEqual(Phase.Patrol);
    });

    it('boundary_manualPausePreservesPositionAndBattery', 0, () => {
      const engine = new PatrolEngine();
      engine.start();
      engine.advance();
      engine.pause();
      const paused = engine.snapshot();
      engine.advance();
      expect(engine.snapshot().cell).assertEqual(paused.cell);
      expect(engine.snapshot().battery).assertEqual(paused.battery);
      expect(engine.snapshot().tick).assertEqual(paused.tick);
      expect(engine.start()).assertTrue();
      engine.advance();
      expect(engine.snapshot().cell !== paused.cell).assertTrue();
    });

    it('abnormal_rejectsInvalidInputsAndPreservesConfiguration', 0, () => {
      const engine = new PatrolEngine();
      const rules = defaultRules();
      rules.resumeAt = 25;
      expect(engine.setRules(rules)).assertFalse();
      expect(engine.setRoute([])).assertFalse();
      expect(engine.setRoute([2, 2])).assertFalse();
      expect(engine.setRoute([55])).assertFalse();
      expect(engine.setBattery(101)).assertFalse();
      expect(engine.snapshot().rules.resumeAt).assertEqual(80);
      expect(engine.snapshot().route.length).assertEqual(3);
      expect(engine.snapshot().battery).assertEqual(100);
    });

    it('abnormal_depletedRobotStopsUntilReset', 0, () => {
      const engine = new PatrolEngine();
      engine.start();
      engine.advance();
      const position = engine.snapshot().cell;
      engine.setBattery(0);
      engine.advance();
      expect(engine.snapshot().phase).assertEqual(Phase.Depleted);
      expect(engine.snapshot().cell).assertEqual(position);
      expect(engine.snapshot().active).assertFalse();
      expect(engine.start()).assertFalse();
      engine.reset();
      expect(engine.snapshot().phase).assertEqual(Phase.Ready);
      expect(engine.snapshot().cell).assertEqual(DOCK);
    });

    it('restore_snapshotKeepsRulesRouteAndPosition', 0, () => {
      const engine = new PatrolEngine();
      const rules = defaultRules();
      rules.returnBelow = 40;
      engine.setRules(rules);
      engine.setRoute([57, 2]);
      engine.start();
      engine.advance();
      const before = engine.snapshot();
      const loaded = new PatrolEngine(decodeSnapshot(JSON.stringify(before))).snapshot();
      expect(loaded.cell).assertEqual(before.cell);
      expect(loaded.battery).assertEqual(before.battery);
      expect(loaded.rules.returnBelow).assertEqual(40);
      expect(loaded.route[0]).assertEqual(57);
      expect(loaded.events.length).assertEqual(before.events.length);
      expect(loaded.active).assertFalse();
    });

    it('abnormal_rejectsCorruptSnapshot', 0, () => {
      expect(decodeSnapshot('{invalid') === undefined).assertTrue();
      expect(decodeSnapshot('{"version":1,"phase":"patrol","battery":120}') === undefined).assertTrue();
    });
  });
}
