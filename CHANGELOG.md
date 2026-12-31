# Changelog

## [0.5.0](https://github.com/sabadia/lekhapoth/compare/v0.4.0...v0.5.0) (2026-12-31)


### Features

* add tenant hostnames and a search indexing switch ([#90](https://github.com/sabadia/lekhapoth/issues/90)) ([49312c9](https://github.com/sabadia/lekhapoth/commit/49312c92a9523ec1bade11effac218a4a492fa1c0d0fd4e6b6ca57aac80464fb)), refs [#89](https://github.com/sabadia/lekhapoth/issues/89)
* allow listening on every interface ([#87](https://github.com/sabadia/lekhapoth/issues/87)) ([1587ae1](https://github.com/sabadia/lekhapoth/commit/1587ae1dce4c919dabc75378470ef7704b3ebbdd8ab1df2a65d032d9511e9435)), refs [#86](https://github.com/sabadia/lekhapoth/issues/86)

## [0.4.0](https://github.com/sabadia/lekhapoth/compare/v0.3.0...v0.4.0) (2026-12-31)


### Features

* add metadata, sitemap, feed and robots per tenant ([#83](https://github.com/sabadia/lekhapoth/issues/83)) ([e963dfe](https://github.com/sabadia/lekhapoth/commit/e963dfe7d12084f146ad7aa07690dc397df243cb7b621e734d7ca82ceb708a18)), refs [#25](https://github.com/sabadia/lekhapoth/issues/25)
* add the self-updating deploy unit with backup and rollback ([#85](https://github.com/sabadia/lekhapoth/issues/85)) ([a8f3587](https://github.com/sabadia/lekhapoth/commit/a8f358738968cf8d45a93c9003de297b850e571ddc149c9302be40066a8c4c32)), refs [#27](https://github.com/sabadia/lekhapoth/issues/27)

## [0.3.0](https://github.com/sabadia/lekhapoth/compare/v0.2.0...v0.3.0) (2026-12-31)


### Features

* add search for Bangla and English ([#80](https://github.com/sabadia/lekhapoth/issues/80)) ([be7ec04](https://github.com/sabadia/lekhapoth/commit/be7ec04ced4c32b1f712c3dc425263a61f539647acb49f131819fe14be7040be)), refs [#24](https://github.com/sabadia/lekhapoth/issues/24)
* add the age gate and adult labelling ([#82](https://github.com/sabadia/lekhapoth/issues/82)) ([3c7b7b1](https://github.com/sabadia/lekhapoth/commit/3c7b7b1eeb0133fbc4a6e9447508649d4936f65ee4872e9b79c390f19854643f)), refs [#81](https://github.com/sabadia/lekhapoth/issues/81)
* add the Bangla and English message catalogue ([#76](https://github.com/sabadia/lekhapoth/issues/76)) ([8209820](https://github.com/sabadia/lekhapoth/commit/820982041ba9753dc329472931d6309dfab4a7ca306a944f09f32f1fad338965)), refs [#20](https://github.com/sabadia/lekhapoth/issues/20)
* add the page layout, styles and Bangla font ([#77](https://github.com/sabadia/lekhapoth/issues/77)) ([da9873f](https://github.com/sabadia/lekhapoth/commit/da9873f96768d55c5fb10679a589a973f1fafbe0501d7afd06a4e7b8d4ee187e)), refs [#21](https://github.com/sabadia/lekhapoth/issues/21)
* add the public /api/v1 with rate limits ([#79](https://github.com/sabadia/lekhapoth/issues/79)) ([6c581bd](https://github.com/sabadia/lekhapoth/commit/6c581bdfb3a4fd85f37b4f66dbab03254cdd959f387ba04b08b93ea4dbdd89b3)), refs [#23](https://github.com/sabadia/lekhapoth/issues/23)
* add the reader pages in Bangla and English ([#78](https://github.com/sabadia/lekhapoth/issues/78)) ([a2c76a8](https://github.com/sabadia/lekhapoth/commit/a2c76a8dfbd09eca500d28bc9247082e25dbe6ef283f088cc920a9b4132160f9)), refs [#22](https://github.com/sabadia/lekhapoth/issues/22)


### Bug Fixes

* import the dump line by line ([#74](https://github.com/sabadia/lekhapoth/issues/74)) ([df0999f](https://github.com/sabadia/lekhapoth/commit/df0999fcacbc7d40e7855ba25720868093d96f0986b87d91619cf5d1efb5f17f)), refs [#73](https://github.com/sabadia/lekhapoth/issues/73)

## [0.2.0](https://github.com/sabadia/lekhapoth/compare/v0.1.1...v0.2.0) (2026-12-31)


### Features

* add Bangla text normalisation, slugs and synopses ([#62](https://github.com/sabadia/lekhapoth/issues/62)) ([0036ae2](https://github.com/sabadia/lekhapoth/commit/0036ae23887ddb01ea89e0a3562c2cbc7bc69d766534fb164ecdb81ebc75df08)), refs [#13](https://github.com/sabadia/lekhapoth/issues/13)
* add structured request logs ([#69](https://github.com/sabadia/lekhapoth/issues/69)) ([a515935](https://github.com/sabadia/lekhapoth/commit/a5159358f9682a3b1a2cc4662f3175f22cdb9a76b68d263952227d7ef7c9bc5e)), refs [#17](https://github.com/sabadia/lekhapoth/issues/17)
* add the control database and tenant resolution by host ([#64](https://github.com/sabadia/lekhapoth/issues/64)) ([7a20301](https://github.com/sabadia/lekhapoth/commit/7a20301d7f2d2910dcc23c5ad64b1cccf0d582d6c331b1eec3b13f4c55d8ce4b)), refs [#14](https://github.com/sabadia/lekhapoth/issues/14)
* add the tenant database schema and content repository ([#67](https://github.com/sabadia/lekhapoth/issues/67)) ([688f68b](https://github.com/sabadia/lekhapoth/commit/688f68b9f0a50c3ceb2101ca8e5c494eb5768aaf2a3808a2223ca02cc6b3c151)), refs [#15](https://github.com/sabadia/lekhapoth/issues/15)
* import the old Postgres data into a tenant ([#70](https://github.com/sabadia/lekhapoth/issues/70)) ([d93b038](https://github.com/sabadia/lekhapoth/commit/d93b038cfe8eb0c678fa73b8abe5ae9d0fce115d00fb8b1cd2d1aca901516790)), refs [#18](https://github.com/sabadia/lekhapoth/issues/18)
* serve tenants by hostname ([#68](https://github.com/sabadia/lekhapoth/issues/68)) ([25916c5](https://github.com/sabadia/lekhapoth/commit/25916c5d9dac632dce981eeb8b9046fd202d47d44bf65a04fc51c1e1335eea11)), refs [#16](https://github.com/sabadia/lekhapoth/issues/16)

## [0.1.1](https://github.com/sabadia/lekhapoth/compare/v0.1.0...v0.1.1) (2026-12-31)


### Bug Fixes

* build releases with the same script CI runs ([#58](https://github.com/sabadia/lekhapoth/issues/58)) ([1a0e46c](https://github.com/sabadia/lekhapoth/commit/1a0e46c69882958725db7caa8e2c93cfae69b36bff46f2720d2411aefa1e62fc)), refs [#57](https://github.com/sabadia/lekhapoth/issues/57)

## 0.1.0 (2026-12-31)


### Features

* add the version command ([#55](https://github.com/sabadia/lekhapoth/issues/55)) ([30eab9c](https://github.com/sabadia/lekhapoth/commit/30eab9ca3cb7a4ddb3443bd436ca37af4396b22423060e2cd48b8d0adce4964b)), refs [#54](https://github.com/sabadia/lekhapoth/issues/54)
