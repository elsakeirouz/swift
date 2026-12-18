// RUN: %target-swift-emit-silgen -Xllvm -sil-print-types -enable-sil-opaque-values %s | %FileCheck %s --check-prefix=OV
// RUN: %target-swift-emit-silgen -Xllvm -sil-print-types %s | %FileCheck %s --check-prefix=ADDR
// RUN: %target-swift-emit-sil -sil-verify-all -enable-sil-opaque-values %s -o /dev/null

// A typed throw whose error type is an associated type of an opened existential
// is a direct, owned value with opaque values: the error block argument of the
// try_apply is an object, as it is when the callee is a plain generic.

protocol P<Subject> {
  associatedtype Subject
  associatedtype Failure: Error
  func update(subject: inout Subject) throws(Failure)
}

// OV-LABEL: sil hidden [ossa] [opaque] @$s{{.*}}callThroughAnyP{{.*}} :
// OV:         try_apply {{%[0-9]+}}<@opened({{.*}}, any P<T>) Self>({{.*}}) : {{.*}} -> @error_indirect τ_0_0.Failure, normal [[NORMAL:bb[0-9]+]], error [[ERROR:bb[0-9]+]]
// OV:       [[ERROR]]([[FAILURE:%[0-9]+]] : @owned $(@opened({{.*}}, any P<T>) Self).Failure):
// OV:         [[BOX:%[0-9]+]] = alloc_existential_box $any Error, $(@opened({{.*}}, any P<T>) Self).Failure
// OV:         [[PROJECTION:%[0-9]+]] = project_existential_box $(@opened({{.*}}, any P<T>) Self).Failure in [[BOX]]
// OV:         store [[FAILURE]] to [init] [[PROJECTION]]
// OV:       } // end sil function

// ADDR-LABEL: sil hidden [ossa] @$s{{.*}}callThroughAnyP{{.*}} :
// ADDR:         [[ERRORBUF:%[0-9]+]] = alloc_stack $(@opened({{.*}}, any P<T>) Self).Failure
// ADDR:         try_apply {{%[0-9]+}}<@opened({{.*}}, any P<T>) Self>([[ERRORBUF]], {{.*}}) : {{.*}} -> @error_indirect τ_0_0.Failure
// ADDR:       } // end sil function
func callThroughAnyP<T>(_ p: any P<T>, _ t: inout T) throws {
  try p.update(subject: &t)
}
