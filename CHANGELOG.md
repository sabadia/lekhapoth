# Changelog

## [0.9.0](https://github.com/sabadia/lekhapoth/compare/v0.8.0...v0.9.0) (2026-12-31)


### Features

* add the content editor, revisions, scheduling and bulk actions ([#109](https://github.com/sabadia/lekhapoth/issues/109)) ([117f5aa](https://github.com/sabadia/lekhapoth/commit/117f5aaf46f80c7e29ade2a5eed13baec573b25a9f19ad24dfc036e6bcd1aef2)), refs [#34](https://github.com/sabadia/lekhapoth/issues/34)
* add the reports queue, takedown and restore and the audit log ([#108](https://github.com/sabadia/lekhapoth/issues/108)) ([ea47f60](https://github.com/sabadia/lekhapoth/commit/ea47f6065e2c120c3a24fd547d05611f93b8d419992bdc8221fb389c6561943f)), refs [#37](https://github.com/sabadia/lekhapoth/issues/37)


### Bug Fixes

* retry the worker's database steps instead of exiting ([#107](https://github.com/sabadia/lekhapoth/issues/107)) ([1be0489](https://github.com/sabadia/lekhapoth/commit/1be04895e1e87aa1b6ec7555016c0ff306704933c07264ee2a5e6a4c8e4d61da)), refs [#106](https://github.com/sabadia/lekhapoth/issues/106)

## [0.8.0](https://github.com/sabadia/lekhapoth/compare/v0.7.0...v0.8.0) (2026-12-31)


### Features

* add tenant settings for features, branding, menu and pages ([#111](https://github.com/sabadia/lekhapoth/issues/111)) ([4cd6b92](https://github.com/sabadia/lekhapoth/commit/4cd6b92e917d3b1f217feed2c8c395e60da50fe154c8067094973d3a5e573de1)), refs [#38](https://github.com/sabadia/lekhapoth/issues/38)

## [0.7.0](https://github.com/sabadia/lekhapoth/compare/v0.6.0...v0.7.0) (2026-12-31)


### Features

* add reactions, follows, the following page and reports ([#104](https://github.com/sabadia/lekhapoth/issues/104)) ([d820731](https://github.com/sabadia/lekhapoth/commit/d82073106b866496c5fa71be4b039a6b950019fe184e2849e2e955c05094b3aa)), refs [#32](https://github.com/sabadia/lekhapoth/issues/32)

## [0.6.0](https://github.com/sabadia/lekhapoth/compare/v0.5.0...v0.6.0) (2026-12-31)


### Features

* add daily backups with restore, and offline reading ([#97](https://github.com/sabadia/lekhapoth/issues/97)) ([db1cc64](https://github.com/sabadia/lekhapoth/commit/db1cc64c92160cd7dabbfa60839fc2a95bcc8623bff929d27dcf239d7995fdc3)), refs [#48](https://github.com/sabadia/lekhapoth/issues/48)
* add email verification and password reset ([#99](https://github.com/sabadia/lekhapoth/issues/99)) ([57bb1f3](https://github.com/sabadia/lekhapoth/commit/57bb1f336252001467db0e7917330309da3537d806641aa029f38258b246839e)), refs [#30](https://github.com/sabadia/lekhapoth/issues/30)
* add registration, sign-in and sessions per tenant ([#91](https://github.com/sabadia/lekhapoth/issues/91)) ([21cc686](https://github.com/sabadia/lekhapoth/commit/21cc6867d9b9ec18489bb1ffa5e13f6717e4fb077f6963cacf26ca02dad78de7)), refs [#29](https://github.com/sabadia/lekhapoth/issues/29)
* add the job worker and account deletion ([#95](https://github.com/sabadia/lekhapoth/issues/95)) ([c2e7255](https://github.com/sabadia/lekhapoth/commit/c2e7255785a3e9a7bfa32d0992af307ef2a7f97e32dd473c4ae85facac94a4ea)), refs [#47](https://github.com/sabadia/lekhapoth/issues/47)
* add the reader library, reading history and old-site import ([#94](https://github.com/sabadia/lekhapoth/issues/94)) ([e1af536](https://github.com/sabadia/lekhapoth/commit/e1af536f95fe33e697425bc69a78d3866a053ba43816245a9509666523f66f80)), refs [#31](https://github.com/sabadia/lekhapoth/issues/31)
* add the tenant admin with users, roles and permissions ([#96](https://github.com/sabadia/lekhapoth/issues/96)) ([53a1384](https://github.com/sabadia/lekhapoth/commit/53a1384e67084e613b6d0b0516563f28ed4c28e26e336253694c5ef07be75f30)), refs [#36](https://github.com/sabadia/lekhapoth/issues/36)
* write a tenant's legal pages from the command line ([#103](https://github.com/sabadia/lekhapoth/issues/103)) ([560cd41](https://github.com/sabadia/lekhapoth/commit/560cd416a2d2aca7bb746b4f71f789e90218c6e85766b24c121f5bbefdc82220)), refs [#102](https://github.com/sabadia/lekhapoth/issues/102)


### Bug Fixes

* lay pages out as a centred column again ([#101](https://github.com/sabadia/lekhapoth/issues/101)) ([21628d2](https://github.com/sabadia/lekhapoth/commit/21628d252264afae3f7c41393837f341cc082cb85c6be50d45e98b7da4f58749)), refs [#100](https://github.com/sabadia/lekhapoth/issues/100)
* stop the rate limit test depending on machine speed ([#98](https://github.com/sabadia/lekhapoth/issues/98)) ([dd84f84](https://github.com/sabadia/lekhapoth/commit/dd84f8429b516faff605f5627a3399419db476d7f1b3e0cae2ce17d81f6de791)), refs [#92](https://github.com/sabadia/lekhapoth/issues/92)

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
