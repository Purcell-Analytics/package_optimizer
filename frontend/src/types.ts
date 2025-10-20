export interface Package {
  name: string;
  height: number;
  width: number;
  length: number;
  weight: number;
}

export interface ClassifiedPackage extends Package {
  volume: number;
  category: 'STANDARD' | 'SPECIAL' | 'REJECTED';
  isBulky: boolean;
  isHeavy: boolean;
}

export interface SortRequest {
  packages: Package[];
}

export interface SortResponse {
  packages: ClassifiedPackage[];
}
