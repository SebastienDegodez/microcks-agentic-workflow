import { Given, When, Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

Given('un dépôt dont l\'API {string} n\'a qu\'un contrat', function (api) {
  this.contractOnly(api);
});

Given('dont l\'API {string} n\'a qu\'un contrat', function (api) {
  this.contractOnly(api);
});

Given('un dépôt dont l\'API {string} a déjà des exemples écrits à la main', function (api) {
  this.addApi(api);
});

Given('un dépôt dont l\'API {string} a un contrat qui n\'est pas de l\'OpenAPI', function (api) {
  this.write(`apis/${api}/openapi.yaml`, 'not: an openapi document\n');
});

When('le niveau 1 s\'exécute', function () {
  this.result = this.run('level1.sh', [this.repo, this.out]);
});

When('le niveau 1 s\'exécute deux fois', function () {
  this.first = this.run('level1.sh', [this.repo, join(this.repo, '.first')]);
  this.second = this.run('level1.sh', [this.repo, join(this.repo, '.second')]);
});

function manifest(world) {
  return world.json(join(world.out, 'manifest.json'));
}

function apiOf(world, name) {
  const api = manifest(world).apis.find((entry) => entry.name === name);
  assert.ok(api, `no API ${name} in the manifest`);
  return api;
}

Then('une proposition d\'APIExamples existe pour {string}', function (api) {
  assert.ok(this.exists(join(this.out, api, 'examples.yaml')), this.result.stdout + this.result.stderr);
});

Then('aucune proposition n\'existe pour {string}', function (api) {
  assert.ok(!this.exists(join(this.out, api, 'examples.yaml')));
});

Then('la proposition couvre l\'opération {string}', function (operation) {
  const proposals = manifest(this).apis.flatMap((api) => api.operations);
  const covered = proposals.find((entry) => entry.key === operation);
  assert.ok(covered?.proposed.length > 0, `${operation} has no proposed example`);
});

Then('le manifeste liste l\'opération {string} de {string}', function (operation, api) {
  assert.ok(apiOf(this, api).operations.some((entry) => entry.key === operation));
});

Then('le manifeste compte {int} exemple(s) existant(s) pour {string}', function (count, api) {
  assert.equal(apiOf(this, api).existingExamples, count);
});

Then('le manifeste signale que {string} n\'a aucune réponse d\'erreur proposée', function (operation) {
  const entry = manifest(this).apis.flatMap((api) => api.operations).find((op) => op.key === operation);
  assert.ok(entry.gaps.includes('no-error-response'), JSON.stringify(entry));
});

Then('les deux propositions pour {string} sont identiques octet pour octet', function (api) {
  assert.equal(this.first.status, 0, this.first.stderr);
  const first = readFileSync(join(this.repo, '.first', api, 'examples.yaml'));
  const second = readFileSync(join(this.repo, '.second', api, 'examples.yaml'));
  assert.ok(first.equals(second));
});

Then('le niveau 1 échoue en nommant l\'API {string}', function (api) {
  assert.notEqual(this.result.status, 0);
  assert.match(this.result.stdout + this.result.stderr, new RegExp(api));
  assert.ok(manifest(this).failures.some((failure) => failure.api === api));
});
